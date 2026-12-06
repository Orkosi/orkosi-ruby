# Generated from the Orkosi public API by scripts/public-sdk in the Orkosi platform repository. Do not edit.
# frozen_string_literal: true

module Orkosi
  module Resources
    # billing
    class Billing < Resource
      # Spend summary of the workspace
      # GET /costs
      def costs
        @client.request("GET", "/costs")
      end

      # Credit balance of the workspace
      # GET /credits
      def get_credits
        @client.request("GET", "/credits")
      end

      # Credit charges of the last days, per task
      # GET /credits/ledger
      # Query: days, limit
      def get_credits_ledger(query = nil)
        @client.request("GET", "/credits/ledger", query: query)
      end

      # A payment link for the person: the plan, or a credit pack
      # POST /billing/payment-link
      def create_payment_link(body = nil)
        @client.request("POST", "/billing/payment-link", body: body)
      end
    end
  end
end
