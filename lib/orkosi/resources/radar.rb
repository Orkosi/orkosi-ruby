# Generated from the Orkosi public API by scripts/public-sdk in the Orkosi platform repository. Do not edit.
# frozen_string_literal: true

module Orkosi
  module Resources
    # Brand radar: what is said about a business on the web, Reddit, X and elsewhere, which mentions are harmful,
    # and who is behind each website
    class Radar < Resource
      # The brand radar of one product
      # GET /radar
      # Query: product_slug
      def get_brand_radar(query = nil)
        @client.request("GET", "/radar", query: query)
      end

      # Set the brand radar up for a product, or change what it watches
      # PUT /radar/monitor
      def save_brand_radar_monitor(body)
        @client.request("PUT", "/radar/monitor", body: body)
      end

      # Every monitor of the workspace
      # GET /radar/monitors
      def list_brand_radar_monitors
        @client.request("GET", "/radar/monitors")
      end

      # One monitor: figures, last scans, the watched website
      # GET /radar/monitors/{id}
      def get_brand_radar_monitor(id)
        @client.request("GET", "/radar/monitors/#{e(id)}")
      end

      # The last scans of a monitor
      # GET /radar/monitors/{id}/scans
      def list_brand_radar_scans(id)
        @client.request("GET", "/radar/monitors/#{e(id)}/scans")
      end

      # Start a scan now
      # POST /radar/monitors/{id}/scans
      def start_brand_radar_scan(id)
        @client.request("POST", "/radar/monitors/#{e(id)}/scans")
      end

      # The mentions a monitor holds
      # GET /radar/monitors/{id}/mentions
      # Query: source, sentiment, harmful, status, q, limit, offset
      def list_brand_radar_mentions(id, query = nil)
        @client.request("GET", "/radar/monitors/#{e(id)}/mentions", query: query)
      end

      # What the watched website shows to the outside
      # GET /radar/monitors/{id}/site
      # Query: fresh
      def get_brand_radar_own_site(id, query = nil)
        @client.request("GET", "/radar/monitors/#{e(id)}/site", query: query)
      end

      # One mention with what is known about its website
      # GET /radar/mentions/{id}
      # Query: fresh
      def get_brand_radar_mention(id, query = nil)
        @client.request("GET", "/radar/mentions/#{e(id)}", query: query)
      end

      # Mark a mention reviewed, dismissed or new again
      # PATCH /radar/mentions/{id}
      def update_brand_radar_mention(id, body)
        @client.request("PATCH", "/radar/mentions/#{e(id)}", body: body)
      end

      # Hand a mention to the product’s agents as a task
      # POST /radar/mentions/{id}/task
      def create_brand_radar_mention_task(id)
        @client.request("POST", "/radar/mentions/#{e(id)}/task")
      end
    end
  end
end
