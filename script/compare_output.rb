# frozen_string_literal: true

# Compares cocina_display output for two sets of Cocina records, e.g. the
# original and migrated records produced by dor-services-app's
# bin/export-migrated-cocina, to show how a Cocina migration (or schema change)
# affects what consumers of this gem would display or index.
#
# Both inputs are JSONL files (optionally zstd compressed) with one Cocina
# record per line, in the same order. Each pair of records is loaded into a
# CocinaRecord and the fields chosen by Field.all are called on both: public
# methods defined by this gem that take no required, splat, or double-splat
# arguments, except aliases and EXCLUDED_METHODS, plus the keyword argument
# variants in VARIANTS. The results are normalized to plain data (strings,
# arrays, hashes) and compared.
#
# Usage:
# $ bundle exec ruby script/compare_output.rb ORIGINAL.jsonl.zst MIGRATED.jsonl.zst [options]
#
# Run with --help for options.

require "json"
require "optparse"
require "parallel"
require "cocina_display"

# Record pairs sent to a worker at a time.
BATCH_SIZE = 100

# Methods that are not output, need network access, or duplicate other methods.
EXCLUDED_METHODS = %i[
  cocina path member_enumeration
  release_metadata released_to? released_to_sitemap? released_to_searchworks? released_to_earthworks?
].freeze

# Keyword argument variants that consumers use, in addition to the defaults.
VARIANTS = {
  main_contributor_name: {with_date: true},
  additional_contributor_names: {with_date: true},
  person_contributor_names: {with_date: true},
  contributor_names_by_role: {with_date: true},
  title_display_data: {exclude_primary: true},
  pub_date: {ignore_qualified: true},
  pub_date_edtf: {ignore_qualified: true},
  pub_date_sort_str: {ignore_qualified: true},
  pub_year_int: {ignore_qualified: true},
  pub_year_ints: {ignore_qualified: true},
  pub_year_str: {ignore_qualified: true}
}.freeze

# Converts cocina_display return values to plain, comparable data.
module Normalizer
  module_function

  def normalize(value)
    case value
    when nil, String, Numeric, true, false then value
    when Symbol, Date, Time then value.to_s
    when Array, Enumerator then value.map { |item| normalize(item) }
    when Hash then value.to_h { |key, item| [normalize(key), normalize(item)] }
    when CocinaDisplay::DisplayData then value.to_h
    # Its other methods (viewable?, stanford_access?, etc.) are derived from these.
    when CocinaDisplay::ObjectAccess
      {"view" => value.view, "download" => value.download, "location" => value.location,
       "embargo_release_date" => value.embargo_release_date&.to_s}
    when CocinaDisplay::Structural::FileSet then {"type" => value.type, "files" => normalize(value.files)}
    when CocinaDisplay::Structural::File
      {"filename" => value.filename, "mime_type" => value.mime_type, "use" => value.use, "size" => value.size}
    else value.to_s
    end
  end
end

# A field is a method name plus optional keyword arguments.
Field = Data.define(:method_name, :kwargs) do
  # Public CocinaRecord methods that take no required arguments, plus VARIANTS.
  # @return [Array<Field>]
  def self.all
    names = CocinaDisplay::CocinaRecord.public_instance_methods.select do |name|
      method = CocinaDisplay::CocinaRecord.instance_method(name)
      method.owner.name.to_s.start_with?("CocinaDisplay") &&
        method.original_name == name && # skip aliases
        method.parameters.none? { |type, _| %i[req keyreq rest keyrest].include?(type) } &&
        !EXCLUDED_METHODS.include?(name)
    end
    fields = names.sort.map { |name| new(method_name: name, kwargs: {}) }
    fields + VARIANTS.filter_map { |name, kwargs| new(method_name: name, kwargs:) if names.include?(name) }
  end

  def name
    return method_name.to_s if kwargs.empty?

    "#{method_name}(#{kwargs.map { |key, value| "#{key}: #{value}" }.join(", ")})"
  end

  # @return [Object] the normalized result, or an error message if the method raised
  def call(record)
    Normalizer.normalize(record.public_send(method_name, **kwargs))
  rescue => e
    "ERROR #{e.class}: #{e.message}"
  end
end

# Header row for the --csv file.
CSV_HEADER = "druid,field,original,migrated\n"

# A field whose output differs between the original and migrated record at a line index.
Change = Data.define(:index, :druid, :field, :original, :migrated) do
  # @param format [Symbol] :json or :csv
  # @return [String] the change as a line of the --output or --csv file
  def to_line(format)
    (format == :csv) ? to_csv_line : "#{JSON.generate({druid:, field:, original:, migrated:})}\n"
  end

  private

  # Strings are written as is, nil as an empty cell, and other values (arrays, hashes,
  # numbers, booleans) as JSON. Every cell is quoted, so cells may contain commas and newlines.
  def to_csv_line
    cells = [druid, field, original, migrated].map do |value|
      text = case value
      when nil then ""
      when String then value
      else JSON.generate(value)
      end
      "\"#{text.gsub('"', '""')}\""
    end
    "#{cells.join(",")}\n"
  end
end

# File formats for writing every change, by option name.
OUTPUT_FORMATS = {output: :json, csv: :csv}.freeze

# Raised when the two files don't hold the same records in the same order.
class PairingError < StandardError; end

# What a worker returns for one batch of record pairs.
BatchResult = Data.define(:compared, :changed_records, :changes)

# Totals for all the batches compared so far. Only the parent process uses this.
Results = Struct.new(:compared, :changed_records, :change_counts, :examples) do
  def self.empty
    new(0, 0, Hash.new(0), Hash.new { |hash, key| hash[key] = [] })
  end

  # Adds a batch's results, keeping up to +max_examples+ changes per field.
  # Batches are added in input order, so the examples are from the earliest records.
  def add(batch_result, max_examples)
    self.compared += batch_result.compared
    self.changed_records += batch_result.changed_records
    batch_result.changes.each do |change|
      change_counts[change.field] += 1
      examples[change.field] << change if examples[change.field].size < max_examples
    end
    self
  end
end

# Reads the two files in step, in batches of [index, original_line, migrated_line].
# Runs in the parent process. (Not an Enumerator, since Parallel asks for batches from
# several threads, and an external Enumerator can't be resumed from another thread.)
class RecordPairs
  def initialize(original_path, migrated_path, limit)
    @original_path = original_path
    @migrated_path = migrated_path
    @limit = limit
    @originals = open_jsonl(original_path)
    @migrateds = open_jsonl(migrated_path)
    @index = 0
  end

  # Checks that both files have the same number of records, unless stopping early at the limit.
  # @return [Array<Array(Integer, String, String)>] up to +size+ pairs; empty when there are no more
  def next_batch(size)
    batch = []
    while batch.size < size && index != limit && (original_line = originals.gets)
      migrated_line = migrateds.gets
      raise PairingError, "#{migrated_path} has fewer records than #{original_path} (#{index})" if migrated_line.nil?

      batch << [index, original_line, migrated_line]
      @index += 1
    end
    if batch.empty? && limit.nil? && migrateds.gets
      raise PairingError, "#{migrated_path} has more records than #{original_path} (#{index})"
    end
    batch
  end

  def close
    [originals, migrateds].each { |io| close_jsonl(io) }
  end

  private

  attr_reader :original_path, :migrated_path, :limit, :originals, :migrateds, :index

  def open_jsonl(path)
    path.end_with?(".zst") ? IO.popen(["zstd", "-dc", path]) : File.open(path)
  end

  # Stops zstd first if it is still writing, so it does not report a broken pipe.
  def close_jsonl(io)
    Process.kill("TERM", io.pid) if io.pid
  rescue Errno::ESRCH
    # already exited
  ensure
    io.close
  end
end

# Compares batches of record pairs. Runs in the worker processes.
class Comparer
  def initialize(fields:, deep_compact:)
    @fields = fields
    @deep_compact = deep_compact
  end

  # @param batch [Array<Array(Integer, String, String)>] index, original line and migrated line
  # @return [BatchResult]
  def call(batch)
    changes_by_record = batch.map { |index, original_line, migrated_line| compare(index, original_line, migrated_line) }
    BatchResult.new(compared: batch.size,
      changed_records: changes_by_record.count(&:any?),
      changes: changes_by_record.flatten)
  end

  private

  attr_reader :fields, :deep_compact

  # @return [Array<Change>]
  def compare(index, original_line, migrated_line)
    original = load_record(original_line)
    migrated = load_record(migrated_line)
    druid = original.cocina_doc["externalIdentifier"]
    migrated_druid = migrated.cocina_doc["externalIdentifier"]
    if druid != migrated_druid
      raise PairingError, "Records are not in the same order: line #{index + 1} is #{druid} and #{migrated_druid}"
    end

    fields.filter_map do |field|
      original_value = field.call(original)
      migrated_value = field.call(migrated)
      next if original_value == migrated_value

      Change.new(index:, druid:, field: field.name, original: original_value, migrated: migrated_value)
    end
  end

  def load_record(line)
    CocinaDisplay::CocinaRecord.from_json(line, deep_compact:)
  end
end

# Truncates a pair of values to +length+ characters, starting shortly before the
# first character where they differ so that the difference is visible.
def truncate_pair(original_value, migrated_value, length)
  strings = [original_value, migrated_value].map { |value| value.is_a?(String) ? value : JSON.generate(value) }
  shortest = strings.map(&:length).min
  first_difference = (0...shortest).find { |index| strings[0][index] != strings[1][index] } || shortest
  start = [first_difference - (length / 4), 0].max
  strings.map do |string|
    "#{"..." if start.positive?}#{string[start, length]}#{"..." if start + length < string.length}"
  end
end

# Opens the requested change files, writing the CSV header, and closes them after the block.
# @param paths [Hash{Symbol => String}] file paths by format
def with_outputs(paths)
  outputs = paths.to_h do |format, path|
    io = File.open(path, "w")
    io.write(CSV_HEADER) if format == :csv
    [format, io]
  end
  yield outputs
ensure
  outputs&.each_value(&:close)
end

# Sends batches of record pairs to worker processes, and adds up each batch's results and
# writes its changes in this process as the batch finishes. With one process, it compares
# in this process (no fork), which is easier to debug.
# @param outputs [Hash{Symbol => IO}] where to write each change, by format (:json, :csv)
# @return [Results]
def compare(original_path:, migrated_path:, fields:, options:, outputs:)
  pairs = RecordPairs.new(original_path, migrated_path, options[:limit])
  # A lambda rather than an Enumerable, since Parallel reads an Enumerable into memory first.
  # Parallel calls it in a thread, so a pairing error is kept and raised after the workers
  # stop, rather than raised in the thread (where Ruby prints a backtrace for it).
  pairing_error = nil
  next_batch = lambda do
    batch = pairs.next_batch(BATCH_SIZE)
    batch.empty? ? Parallel::Stop : batch
  rescue PairingError => e
    pairing_error = e
    Parallel::Stop
  end
  comparer = Comparer.new(fields:, deep_compact: options[:deep_compact])
  results = Results.empty
  finish = lambda do |_batch, _number, batch_result|
    previous = results.compared
    results.add(batch_result, options[:examples])
    batch_result.changes.each { |change| outputs.each { |format, io| io.write(change.to_line(format)) } }
    warn "Compared #{results.compared} records" if previous / 10_000 < results.compared / 10_000
  end

  processes = (options[:processes] > 1) ? options[:processes] : 0
  # Otherwise each forked worker inherits the buffered CSV header and writes it again when it exits.
  outputs.each_value(&:flush)
  # each rather than map, so that Parallel passes each batch's results to finish without keeping them.
  # finish_in_order keeps the change files in input order.
  Parallel.each(next_batch, in_processes: processes, finish:, finish_in_order: true) { |batch| comparer.call(batch) }
  raise pairing_error if pairing_error

  results
ensure
  pairs&.close
end

def report(results, fields, options)
  puts "Compared #{results.compared} records on #{fields.size} fields."
  puts "#{results.changed_records} records have changed output; " \
       "#{results.compared - results.changed_records} are unchanged."
  if results.change_counts.empty?
    puts "No changes in cocina_display output."
    return
  end

  puts "\nChanged fields (records changed):"
  width = results.change_counts.keys.map(&:length).max
  results.change_counts.sort_by { |name, count| [-count, name] }.each do |name, count|
    puts "  #{name.ljust(width)}  #{count}"
  end

  results.examples.sort.each do |name, changes|
    puts "\n#{name} (#{results.change_counts[name]} records)"
    changes.each do |change|
      original_string, migrated_string = truncate_pair(change.original, change.migrated, options[:width])
      puts "  #{change.druid}"
      puts "    - #{original_string}"
      puts "    + #{migrated_string}"
    end
  end
  written = OUTPUT_FORMATS.keys.filter_map { |option| options[option] }
  puts "\nAll changes written to #{written.join(" and ")}" if written.any?
end

options = {examples: 3, deep_compact: true, width: 300, processes: 1}
parser = OptionParser.new do |opts|
  opts.banner = "Usage: bundle exec ruby script/compare_output.rb ORIGINAL.jsonl[.zst] MIGRATED.jsonl[.zst] [options]"
  opts.on("-p", "--processes N", Integer, "Number of processes. Default is #{options[:processes]}.")
  opts.on("-f", "--fields FIELDS", Array, "Only compare these methods (comma separated). Default is all.")
  opts.on("-e", "--examples N", Integer, "Example records to show per changed field. Default is #{options[:examples]}.")
  opts.on("-o", "--output FILE", "Write every change to a JSONL file ({druid, field, original, migrated} per line).")
  opts.on("--csv FILE", "Write every change to a CSV file (druid, field, original, migrated columns; " \
                        "values that aren't strings are written as JSON).")
  opts.on("-l", "--limit N", Integer, "Only compare the first N records.")
  opts.on("-w", "--width N", Integer, "Truncate example values to N characters. Default is #{options[:width]}.")
  opts.on("--[no-]deep-compact", "Remove blank values before loading, as CocinaRecord.fetch does. Default is true.") do |value|
    options[:deep_compact] = value
  end
  opts.on("--list-fields", "List the fields that would be compared and exit.")
  opts.on("-h", "--help", "Displays help.") do
    puts opts
    exit
  end
end
parser.parse!(into: options)

fields = Field.all
if options[:fields]
  unknown = options[:fields].map(&:to_sym) - fields.map(&:method_name)
  abort("Unknown fields: #{unknown.join(", ")}") if unknown.any?
  fields = fields.select { |field| options[:fields].include?(field.method_name.to_s) }
end

if options[:"list-fields"]
  puts fields.map(&:name)
  exit
end

if ARGV.size != 2
  puts parser
  exit 1
end
ARGV.each { |path| abort("File not found: #{path}") unless File.file?(path) }

output_paths = OUTPUT_FORMATS.filter_map { |option, format| [format, options[option]] if options[option] }.to_h
begin
  results = with_outputs(output_paths) do |outputs|
    compare(original_path: ARGV[0], migrated_path: ARGV[1], fields:, options:, outputs:)
  end
rescue PairingError => e
  abort(e.message)
end
report(results, fields, options)
