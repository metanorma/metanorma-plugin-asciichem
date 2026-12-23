# frozen_string_literal: true

require 'asciichem'

module Metanorma
  module Plugin
    # AsciiChem integration for Metanorma (TODO.impl 49; TODO.v2 08
    # section 3): chemistry in AsciiDoc documents parses to MathML for
    # rendering, and `@cite`-annotated molecules resolve to dataset-type
    # Relaton bibitems collected into the document bibliography - one
    # bibitem per (source, substance), anchored by InChIKey.
    #
    # Following the Metanorma plugin contract (lutaml, glossarist),
    # this gem exposes the extension classes and does NOT register
    # them with the host itself; the host converter registers what it
    # needs:
    #
    #   Asciidoctor::Extensions.register do
    #     treeprocessor Metanorma::Plugin::Asciichem::Extension::ChemTreeprocessor
    #     inline_macro Metanorma::Plugin::Asciichem::Extension::ChemInlineMacro, :chem
    #   end
    module Asciichem
      autoload :Citations, 'metanorma/plugin/asciichem/citations'
      autoload :Extension, 'metanorma/plugin/asciichem/extension'
      autoload :Renderer, 'metanorma/plugin/asciichem/renderer'

      # Ractor contract (metanorma-plugin-asciichem#25): metanorma
      # compiles documents in non-main Ractors. The plugin's own state
      # is read-only (frozen literals). AsciiChem's PARG engine
      # publishes its native grammar handle through AsciiChem::Global
      # on the first parse in the main Ractor, and non-main Ractors can
      # only parse after that. Idempotent; must run in the main Ractor
      # (after load, before workers spawn).
      def self.publish_ractor_state!
        unless Ractor.current == Ractor.main
          raise Ractor::IsolationError,
                'Metanorma::Plugin::Asciichem.publish_ractor_state! must ' \
                'run in the main Ractor'
        end

        AsciiChem.parse('H_2O')
        unless Ractor.shareable?(AsciiChem::Global[:parg_handle])
          raise Ractor::IsolationError,
                'the AsciiChem grammar handle is not Ractor-shareable'
        end

        true
      end
    end
  end
end
