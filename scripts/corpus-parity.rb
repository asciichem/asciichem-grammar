# frozen_string_literal: true

# Corpus parity harness (P1a): every fixture with an "input" and a
# "parses" expectation must accept/reject identically under the PARG
# artifact. Usage:
#   ruby scripts/corpus-parity.rb /path/to/asciichem-tests/corpus/fixtures
require "json"
require "parsanol"
require "parsanol/parg"

fixtures_dir = ARGV[0] || "/Users/mulgogi/src/asciichem/asciichem-tests/corpus/fixtures"
src = File.read(File.join(__dir__, "..", "grammar/asciichem.parg"))
doc = Parsanol::PARG::Frontend.parse(src)
compiled = Parsanol::PARG::Compiler.compile(doc)
artifact_path = "/tmp/asciichem-grammar-parity.json"
File.write(artifact_path, JSON.generate(compiled.envelope))
artifact = Parsanol::PARG::Artifact.load(artifact_path)

total = 0
mismatches = []
# Runtime-level rejects: fixtures whose expectation lives at the
# runtime layer, beyond the grammar. The PARG carries @smiles("...")
# payloads as opaque quoted data (validity belongs to the runtime's
# SMILES reader), so a payload-rejecting fixture rejects at runtime
# while the grammar alone accepts it. The runtimes' corpus gates
# enforce those fixtures; the GRAMMAR parity harness skips exactly
# the ids listed here. When a runtime gains the capability (e.g.
# dot components, chemomer#131), the fixture flips and the entry
# is removed.
#
# The mechanism / spectrum / calculation body rejections are the same
# split: the PARG captures each `{...}` body opaquely, and the body
# parsers in every runtime (not the grammar) reject an empty mechanism
# clause, a peak without its separator, and a calculation property
# without its separator (asciichem-tests 0.35.0).
#
# The nucleic / peptide / polymer rejections follow the same pattern
# (asciichem-tests 0.38.0): the PARG captures each body and parameter
# list opaquely, and the runtime builders validate base letters, residue
# codes, directions and parameter names.
RUNTIME_LEVEL_REJECTS = %w[
  structure-reference/dot-components
  fuzz/21-beyond-formula-edges-24
  fuzz/21-beyond-formula-edges-25
  fuzz/21-beyond-formula-edges-26
  reject/mechanism-interior-empty-clause
  reject/spectrum-peak-without-separator
  reject/calculation-property-without-separator
  nucleic/reject-dna-u
  nucleic/reject-rna-t
  nucleic/reject-invalid-base
  peptide/reject-direction
  peptide/reject-unknown-residue
  peptide/reject-unknown-one-letter
  polymer/reject-unknown-param
  polymer/reject-unknown-block-param
].freeze

Dir.glob(File.join(fixtures_dir, "*.json")).sort.each do |file|
  data = JSON.parse(File.read(file))
  items = data.is_a?(Array) ? data : [data]
  items.flatten.each do |fixture|
    next unless fixture.is_a?(Hash) && fixture["input"] && fixture.key?("parses")
    next if RUNTIME_LEVEL_REJECTS.include?(fixture["id"])

    total += 1
    input = fixture["input"]
    expected = fixture["parses"]
    begin
      artifact.parse("formula", input)
      actual = true
    rescue StandardError
      actual = false
    end
    next if actual == expected

    mismatches << [fixture["id"] || File.basename(file), input, expected, actual]
  end
end

puts "checked: #{total}"
puts "mismatches: #{mismatches.length}"
mismatches.each do |id, input, expected, actual|
  puts "  #{id}: input=#{input.inspect} expected=#{expected} actual=#{actual}"
end
exit(mismatches.empty? ? 0 : 1)
