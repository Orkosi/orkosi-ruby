# Generated from the Orkosi public API by scripts/public-sdk in the Orkosi platform repository. Do not edit.
# frozen_string_literal: true

module Orkosi
  module Resources
    # The products (apps, sites, SaaS) of the workspace
    class Products < Resource
      # List products
      # GET /products
      # Query: limit, offset, status
      def list_products(query = nil)
        @client.request("GET", "/products", query: query)
      end

      # Create a product
      # POST /products
      def create_product(body)
        @client.request("POST", "/products", body: body)
      end

      # Get a product
      # GET /products/{id}
      def get_product(id)
        @client.request("GET", "/products/#{e(id)}")
      end

      # Rename, describe, pause, resume or archive a product
      # PATCH /products/{id}
      def update_product(id, body)
        @client.request("PATCH", "/products/#{e(id)}", body: body)
      end

      # Archive a product (nothing is deleted)
      # DELETE /products/{id}
      def archive_product(id)
        @client.request("DELETE", "/products/#{e(id)}")
      end

      # Status of a product: hosting environments, latest builds/deploys and tasks
      # GET /products/{id}/status
      def get_product_status(id)
        @client.request("GET", "/products/#{e(id)}/status")
      end

      # Analytics of a product: visitors, visits, pageviews, bounce rate, visit duration and the chart
      # GET /products/{id}/analytics
      # Query: period, date, from, to, tz, interval, compare, filters
      def get_product_analytics(id, query = nil)
        @client.request("GET", "/products/#{e(id)}/analytics", query: query)
      end

      # Analytics of a product grouped by one dimension (pages, sources, countries, devices, events…)
      # GET /products/{id}/analytics/breakdown
      # Query: dimension, period, date, from, to, tz, interval, compare, filters, limit, offset, search
      def get_product_analytics_breakdown(id, query = nil)
        @client.request("GET", "/products/#{e(id)}/analytics/breakdown", query: query)
      end

      # Revenue of a product by source: which channel the visitors, sign-ups, customers and revenue came from
      # GET /products/{id}/revenue-sources
      # Query: range, by, model
      def get_product_revenue_sources(id, query = nil)
        @client.request("GET", "/products/#{e(id)}/revenue-sources", query: query)
      end
    end
  end
end
