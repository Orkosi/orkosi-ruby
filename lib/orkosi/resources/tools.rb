# Generated from the Orkosi public API by scripts/public-sdk in the Orkosi platform repository. Do not edit.
# frozen_string_literal: true

module Orkosi
  module Resources
    # Free utilities that run without credits: SEO, text, data, developer, business
    class Tools < Resource
      # The free tools an agent can run, with their input schema
      # GET /tools
      # Query: lang
      def list_free_tools(query = nil)
        @client.request("GET", "/tools", query: query, auth: false)
      end

      # Run one free tool
      # POST /tools/{slug}/run
      # Query: lang
      def run_free_tool(slug, body, query = nil)
        @client.request("POST", "/tools/#{e(slug)}/run", body: body, query: query)
      end
    end
  end
end
