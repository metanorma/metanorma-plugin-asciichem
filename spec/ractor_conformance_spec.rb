# frozen_string_literal: true

require 'spec_helper'
require 'open3'
require 'rbconfig'

# Ractor contract (metanorma-plugin-asciichem#25): metanorma compiles
# documents in non-main Ractors, so the public API has to run there.
#
# Every example runs in a child Ruby process: once a process has spawned a
# Ractor, later examples in it can fail on lazy class-level state, so the
# suite process never creates one.
RSpec.describe 'Ractor conformance' do
  # Runs the block inside Ractor.new in a fresh process and returns its
  # printed result. Ractor#take became Ractor#value in Ruby 4.0.
  def in_child_ractor(args, body)
    script = +"require \"asciidoctor\"\n"
    script << "require \"metanorma-plugin-asciichem\"\n"
    # The Ractor contract: the plugin publishes its AsciiChem state in the
    # main Ractor, before any worker spawns.
    script << "Metanorma::Plugin::Asciichem.publish_ractor_state!\n"
    # Ruby 3.3 cannot autoload from a non-main Ractor: warm the autoloads
    # in the main Ractor first (the parser lazily loads Reaction/Bond etc.
    # on the first parse of each shapes).
    script << "Metanorma::Plugin::Asciichem::Renderer\n"
    script << "Metanorma::Plugin::Asciichem::Citations\n"
    script << "AsciiChem::Model::Formula\n"
    script << "AsciiChem::Model::Molecule\n"
    script << "AsciiChem.parse('2H_2 + O_2 -> 2H_2O')\n"
    script << "AsciiChem.parse(%q{CC(=O)OC1=CC=CC=C1C(=O)O " \
              "@name(\"aspirin\") @cite(\"pubchem\")})\n"
    script << "Metanorma::Plugin::Asciichem::Renderer.mathml(" \
              "Metanorma::Plugin::Asciichem::Renderer.parse(" \
              "'2H_2 + O_2 -> 2H_2O'))\n"
    script << "ractor = Ractor.new(#{args.inspect}) { |*a| #{body} }\n"
    script << "print(RUBY_VERSION.start_with?('3.') ? ractor.take : ractor.value)\n"

    lib = File.expand_path('../lib', __dir__)
    out, err, status = Open3.capture3(RbConfig.ruby, '-I', lib, '-e', script)
    raise "#{err}#{out}" unless status.success?

    out
  end

  it 'renders AsciiChem reaction MathML in a non-main Ractor' do
    result = in_child_ractor(
      '2H_2 + O_2 -> 2H_2O',
      'formula = Metanorma::Plugin::Asciichem::Renderer.parse(a[0]); ' \
      'mathml = Metanorma::Plugin::Asciichem::Renderer.mathml(formula); ' \
      "[formula.class.name, mathml.start_with?('<math'), " \
      "mathml.include?('<?xml'), mathml.include?('<mo>→</mo>'), " \
      "mathml.include?('<mn>2</mn>'), mathml.scan('<msub>').length].inspect"
    )

    expect(result).to eq(
      '["AsciiChem::Model::Formula", true, false, true, true, 3]'
    )
  end

  it 'reads the citation helpers in a non-main Ractor' do
    result = in_child_ractor(
      'CC(=O)OC1=CC=CC=C1C(=O)O @name("aspirin") @cite("pubchem")',
      'formula = Metanorma::Plugin::Asciichem::Renderer.parse(a[0]); ' \
      'molecules = formula.nodes.grep(AsciiChem::Model::Molecule); ' \
      'citations = Metanorma::Plugin::Asciichem::Citations; ' \
      '[citations.cited_sources(molecules), ' \
      "citations.anchor_for('<keyword>inchikey=BSYNRYMUTXBXSQ-UHFFFAOYSA-N</keyword>'), " \
      'citations::BIBLIOGRAPHY_TITLE].inspect'
    )

    expect(result).to eq(
      '[["pubchem"], "BSYNRYMUTXBXSQ-UHFFFAOYSA-N", "Bibliography"]'
    )
  end
end
