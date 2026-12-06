# Generated from the Orkosi public API by scripts/public-sdk in the Orkosi platform repository. Do not edit.
# frozen_string_literal: true

module Orkosi
  module Resources
    # protocols
    class Protocols < Resource
      # List protocols
      # GET /protocols
      # Query: limit, offset
      def list_protocols(query = nil)
        @client.request("GET", "/protocols", query: query)
      end

      # Create a protocol
      # POST /protocols
      def create_protocol(body)
        @client.request("POST", "/protocols", body: body)
      end

      # Get a protocol
      # GET /protocols/{id}
      def get_protocol(id)
        @client.request("GET", "/protocols/#{e(id)}")
      end

      # Run a protocol
      # POST /protocols/{id}/run
      def run_protocol(id, body = nil)
        @client.request("POST", "/protocols/#{e(id)}/run", body: body)
      end
    end
  end
end
