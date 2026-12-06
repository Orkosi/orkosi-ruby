# Generated from the Orkosi public API by scripts/public-sdk in the Orkosi platform repository. Do not edit.
# frozen_string_literal: true

module Orkosi
  module Resources
    # meta
    class Meta < Resource
      # This document
      # GET /openapi.json
      def openapi
        @client.request("GET", "/openapi.json", auth: false)
      end

      # API health
      # GET /health
      def health
        @client.request("GET", "/health", auth: false)
      end
    end
  end
end
