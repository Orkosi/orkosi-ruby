# Generated from the Orkosi public API by scripts/public-sdk in the Orkosi platform repository. Do not edit.
# frozen_string_literal: true

module Orkosi
  module Resources
    # The actions of the Orkosi assistant, for an assistant you bring
    class Workspace < Resource
      # The actions of the Orkosi assistant this key can run
      # GET /actions
      def list_actions
        @client.request("GET", "/actions")
      end

      # Run one action of the Orkosi assistant for the workspace
      # POST /actions/{name}
      def run_action(name, body = nil)
        @client.request("POST", "/actions/#{e(name)}", body: body)
      end

      # Send the answer of the person to a proposed change
      # POST /confirmations/{id}
      def decide_confirmation(id, body = nil)
        @client.request("POST", "/confirmations/#{e(id)}", body: body)
      end
    end
  end
end
