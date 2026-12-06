# Generated from the Orkosi public API by scripts/public-sdk in the Orkosi platform repository. Do not edit.
# frozen_string_literal: true

module Orkosi
  module Resources
    # runs
    class Runs < Resource
      # List agent runs
      # GET /runs
      # Query: limit, offset
      def list_runs(query = nil)
        @client.request("GET", "/runs", query: query)
      end

      # Get an agent run
      # GET /runs/{id}
      def get_run(id)
        @client.request("GET", "/runs/#{e(id)}")
      end
    end
  end
end
