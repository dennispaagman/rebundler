# frozen_string_literal: true

module Rebundler
  class OverrideDeclaration
    attr_reader :node

    def initialize(node:)
      @node = node
    end

    def target
      argument = @node.arguments&.child_nodes&.first
      return "" if argument.nil?

      argument.respond_to?(:unescaped) ? argument.unescaped : argument.slice
    end

    def all? = @node.arguments&.child_nodes&.first.is_a?(Prism::SymbolNode) && target == "all"

    # `override :all` sets the baseline that per-gem overrides refine, so it goes first.
    def sort_key = [all? ? 0 : 1, target.tr("-_", "").downcase]
  end
end
