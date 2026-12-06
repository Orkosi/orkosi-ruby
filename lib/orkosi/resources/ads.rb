# Generated from the Orkosi public API by scripts/public-sdk in the Orkosi platform repository. Do not edit.
# frozen_string_literal: true

module Orkosi
  module Resources
    # Ads: campaigns, ad sets, ads and creatives, put live on Meta
    class Ads < Resource
      # The ad accounts a campaign can run on
      # GET /ads/accounts
      def list_ad_accounts
        @client.request("GET", "/ads/accounts")
      end

      # The objectives a campaign can have
      # GET /ads/objectives
      def list_ad_objectives
        @client.request("GET", "/ads/objectives")
      end

      # Find interests or places to target
      # GET /ads/targeting/search
      # Query: q, type, country, limit
      def search_ad_targeting(query = nil)
        @client.request("GET", "/ads/targeting/search", query: query)
      end

      # The campaigns of the workspace, newest first
      # GET /ads/campaigns
      # Query: limit, offset, status, product, provider
      def list_ad_campaigns(query = nil)
        @client.request("GET", "/ads/campaigns", query: query)
      end

      # Create a campaign as a draft
      # POST /ads/campaigns
      def create_ad_campaign(body)
        @client.request("POST", "/ads/campaigns", body: body)
      end

      # One campaign with its ad sets and ads
      # GET /ads/campaigns/{id}
      def get_ad_campaign(id)
        @client.request("GET", "/ads/campaigns/#{e(id)}")
      end

      # Change a campaign
      # PATCH /ads/campaigns/{id}
      def update_ad_campaign(id, body)
        @client.request("PATCH", "/ads/campaigns/#{e(id)}", body: body)
      end

      # Remove a campaign
      # DELETE /ads/campaigns/{id}
      def delete_ad_campaign(id)
        @client.request("DELETE", "/ads/campaigns/#{e(id)}")
      end

      # Put a campaign live on Meta: real spend starts
      # POST /ads/campaigns/{id}/publish
      def publish_ad_campaign(id, body)
        @client.request("POST", "/ads/campaigns/#{e(id)}/publish", body: body)
      end

      # Pause a live campaign: the spend stops
      # POST /ads/campaigns/{id}/pause
      def pause_ad_campaign(id)
        @client.request("POST", "/ads/campaigns/#{e(id)}/pause")
      end

      # Resume a paused campaign: the spend starts again
      # POST /ads/campaigns/{id}/resume
      def resume_ad_campaign(id, body)
        @client.request("POST", "/ads/campaigns/#{e(id)}/resume", body: body)
      end

      # Impressions, reach, clicks, conversions and spend of a campaign
      # GET /ads/campaigns/{id}/metrics
      # Query: from, to, granularity
      def get_ad_campaign_metrics(id, query = nil)
        @client.request("GET", "/ads/campaigns/#{e(id)}/metrics", query: query)
      end

      # The ad sets of a campaign
      # GET /ads/campaigns/{id}/adsets
      def list_ad_sets(id)
        @client.request("GET", "/ads/campaigns/#{e(id)}/adsets")
      end

      # Add an ad set: an audience and its budget
      # POST /ads/campaigns/{id}/adsets
      def create_ad_set(id, body)
        @client.request("POST", "/ads/campaigns/#{e(id)}/adsets", body: body)
      end

      # Change an ad set
      # PATCH /ads/campaigns/{id}/adsets/{setId}
      def update_ad_set(id, set_id, body)
        @client.request("PATCH", "/ads/campaigns/#{e(id)}/adsets/#{e(set_id)}", body: body)
      end

      # Remove an ad set
      # DELETE /ads/campaigns/{id}/adsets/{setId}
      def delete_ad_set(id, set_id)
        @client.request("DELETE", "/ads/campaigns/#{e(id)}/adsets/#{e(set_id)}")
      end

      # The ads of a campaign
      # GET /ads/campaigns/{id}/ads
      def list_ads(id)
        @client.request("GET", "/ads/campaigns/#{e(id)}/ads")
      end

      # Add an ad: a creative shown to an ad set
      # POST /ads/campaigns/{id}/ads
      def create_ad(id, body)
        @client.request("POST", "/ads/campaigns/#{e(id)}/ads", body: body)
      end

      # Change an ad
      # PATCH /ads/campaigns/{id}/ads/{adId}
      def update_ad(id, ad_id, body)
        @client.request("PATCH", "/ads/campaigns/#{e(id)}/ads/#{e(ad_id)}", body: body)
      end

      # Remove an ad
      # DELETE /ads/campaigns/{id}/ads/{adId}
      def delete_ad(id, ad_id)
        @client.request("DELETE", "/ads/campaigns/#{e(id)}/ads/#{e(ad_id)}")
      end

      # The creatives of the workspace: the text and picture of an ad
      # GET /ads/creatives
      # Query: limit, offset, product, status
      def list_ad_creatives(query = nil)
        @client.request("GET", "/ads/creatives", query: query)
      end

      # Add a creative from text and a picture or video you already have
      # POST /ads/creatives
      def create_ad_creative(body)
        @client.request("POST", "/ads/creatives", body: body)
      end

      # One creative
      # GET /ads/creatives/{id}
      def get_ad_creative(id)
        @client.request("GET", "/ads/creatives/#{e(id)}")
      end

      # Change a creative
      # PATCH /ads/creatives/{id}
      def update_ad_creative(id, body)
        @client.request("PATCH", "/ads/creatives/#{e(id)}", body: body)
      end

      # Remove a creative
      # DELETE /ads/creatives/{id}
      def delete_ad_creative(id)
        @client.request("DELETE", "/ads/creatives/#{e(id)}")
      end

      # Every campaign added up: totals, the daily series and the campaigns
      # GET /ads/metrics/overview
      # Query: from, to, product
      def get_ads_overview(query = nil)
        @client.request("GET", "/ads/metrics/overview", query: query)
      end

      # Pacing per campaign: budget, spent, share of the cap, projected spend and alerts
      # GET /ads/budget
      # Query: from, to, product
      def get_ads_budget(query = nil)
        @client.request("GET", "/ads/budget", query: query)
      end
    end
  end
end
