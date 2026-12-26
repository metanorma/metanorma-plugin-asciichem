# frozen_string_literal: true

# metanorma 3.6.15 calls Ractor.main? — a Ruby 3.4+ predicate — when
# `metanorma/standoc` loads (metanorma/metanorma#2032; fixed on main,
# awaiting the 3.6.16 release). This suite runs on Ruby 3.3, where the
# stdlib has no such method, so it supplies the predicate there. Drop
# this once the metanorma floor is >= 3.6.16.
unless Ractor.respond_to?(:main?)
  class << Ractor
    def main?
      Ractor.current == Ractor.main
    end
  end
end

require 'asciidoctor'
require 'metanorma-plugin-asciichem'
require 'rspec'

# The plugin contract leaves registration to the host; specs play the
# host (the same registration metanorma-standoc performs).
Asciidoctor::Extensions.register do
  treeprocessor Metanorma::Plugin::Asciichem::Extension::ChemTreeprocessor
  inline_macro Metanorma::Plugin::Asciichem::Extension::ChemInlineMacro, :chem
end

RSpec.configure do |config|
  config.expect_with :rspec do |expectations|
    expectations.include_chain_clauses_in_custom_matcher_descriptions = true
  end

  config.disable_monkey_patching!
  config.order = :random
end
