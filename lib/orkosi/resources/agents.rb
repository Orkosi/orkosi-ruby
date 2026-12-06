# Generated from the Orkosi public API by scripts/public-sdk in the Orkosi platform repository. Do not edit.
# frozen_string_literal: true

module Orkosi
  module Resources
    # agents
    class Agents < Resource
      # List agents
      # GET /agents
      # Query: limit, offset
      def list_agents(query = nil)
        @client.request("GET", "/agents", query: query)
      end

      # Create a agent
      # POST /agents
      def create_agent(body)
        @client.request("POST", "/agents", body: body)
      end

      # Get a agent
      # GET /agents/{id}
      def get_agent(id)
        @client.request("GET", "/agents/#{e(id)}")
      end

      # Update a agent
      # PATCH /agents/{id}
      def update_agent(id, body)
        @client.request("PATCH", "/agents/#{e(id)}", body: body)
      end

      # Archive a agent
      # DELETE /agents/{id}
      def delete_agent(id)
        @client.request("DELETE", "/agents/#{e(id)}")
      end
    end
  end
end
