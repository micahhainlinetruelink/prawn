# frozen_string_literal: true

module Prawn
  module Fonts
    # This class generates a CMap that maps single-byte character codes to CIDs.
    # It's used as the encoding of CID-keyed font subsets.
    #
    # @private
    class CIDCMap
      # CMap name.
      NAME = :'Prawn-Subset-H'

      # Character collection of the CIDs.
      SYSTEM_INFO = { Registry: 'Adobe', Ordering: 'Identity', Supplement: 0 }.freeze

      # Maximum number of entries in a single operator.
      MAX_ENTRIES = 100

      # @param mapping [Hash{Integer => Integer}] keys are single-byte character
      #   codes, values are CIDs.
      def initialize(mapping)
        @mapping = mapping
      end

      # Generate CMap.
      #
      # @return [String]
      def generate
        [header, *mappings, footer].join("\n")
      end

      private

      attr_reader :mapping

      def header
        <<~HEADER.chomp
          /CIDInit /ProcSet findresource begin
          12 dict begin
          begincmap
          /CIDSystemInfo 3 dict dup begin
            /Registry (#{SYSTEM_INFO[:Registry]}) def
            /Ordering (#{SYSTEM_INFO[:Ordering]}) def
            /Supplement #{SYSTEM_INFO[:Supplement]} def
          end def
          /CMapName /#{NAME} def
          /CMapType 1 def
          1 begincodespacerange
          <00><FF>
          endcodespacerange
        HEADER
      end

      def mappings
        mapping.each_slice(MAX_ENTRIES).flat_map do |entries|
          [
            "#{entries.length} begincidchar",
            *entries.map { |code, cid| format('<%<code>02X> %<cid>d', code: code, cid: cid) },
            'endcidchar',
          ]
        end
      end

      def footer
        <<~FOOTER.chomp
          endcmap
          CMapName currentdict /CMap defineresource pop
          end
          end
        FOOTER
      end
    end
  end
end
