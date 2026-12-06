# Generated from the Orkosi public API by scripts/public-sdk in the Orkosi platform repository. Do not edit.
# frozen_string_literal: true

module Orkosi
  module Resources
    # templates
    class Templates < Resource
      # List templates
      # GET /templates
      # Query: limit, offset
      def list_templates(query = nil)
        @client.request("GET", "/templates", query: query)
      end

      # Create a template
      # POST /templates
      def create_template(body)
        @client.request("POST", "/templates", body: body)
      end

      # Get a template
      # GET /templates/{id}
      def get_template(id)
        @client.request("GET", "/templates/#{e(id)}")
      end

      # Update a template
      # PATCH /templates/{id}
      def update_template(id, body)
        @client.request("PATCH", "/templates/#{e(id)}", body: body)
      end

      # Archive a template
      # DELETE /templates/{id}
      def delete_template(id)
        @client.request("DELETE", "/templates/#{e(id)}")
      end
    end
  end
end
