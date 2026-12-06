# Generated from the Orkosi public API by scripts/public-sdk in the Orkosi platform repository. Do not edit.
# frozen_string_literal: true

module Orkosi
  module Resources
    # companies
    class Companies < Resource
      # List companies
      # GET /companies
      # Query: limit, offset
      def list_companies(query = nil)
        @client.request("GET", "/companies", query: query)
      end

      # Create a company
      # POST /companies
      def create_company(body)
        @client.request("POST", "/companies", body: body)
      end

      # Get a company
      # GET /companies/{id}
      def get_company(id)
        @client.request("GET", "/companies/#{e(id)}")
      end

      # List members
      # GET /companies/{id}/members
      def list_company_members(id)
        @client.request("GET", "/companies/#{e(id)}/members")
      end

      # Add a member
      # POST /companies/{id}/members
      def add_company_member(id, body)
        @client.request("POST", "/companies/#{e(id)}/members", body: body)
      end

      # Remove a member
      # DELETE /companies/{id}/members/{userId}
      def remove_company_member(id, user_id)
        @client.request("DELETE", "/companies/#{e(id)}/members/#{e(user_id)}")
      end
    end
  end
end
