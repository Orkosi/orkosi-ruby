# Generated from the Orkosi public API by scripts/public-sdk in the Orkosi platform repository. Do not edit.
# frozen_string_literal: true

module Orkosi
  module Resources
    # Sign up and identity
    class Account < Resource
      # Create an account and get an API key
      # POST /signup
      def signup(body)
        @client.request("POST", "/signup", body: body, auth: false)
      end

      # Who am I: workspace, plan, scopes and credit balance
      # GET /me
      def me
        @client.request("GET", "/me")
      end
    end
  end
end
