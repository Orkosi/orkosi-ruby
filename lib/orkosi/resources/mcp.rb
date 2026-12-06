# Generated from the Orkosi public API by scripts/public-sdk in the Orkosi platform repository. Do not edit.
# frozen_string_literal: true

module Orkosi
  module Resources
    # Model Context Protocol transport
    class Mcp < Resource
      # Transport note: this server answers POST only (no server-sent events)
      # GET /mcp
      def mcp_info
        @client.request("GET", "/mcp", auth: false)
      end

      # Model Context Protocol endpoint (Streamable HTTP, stateless)
      # POST /mcp
      def mcp(body)
        @client.request("POST", "/mcp", body: body)
      end
    end
  end
end
