# Generated from the Orkosi public API by scripts/public-sdk in the Orkosi platform repository. Do not edit.
# frozen_string_literal: true

module Orkosi
  module Resources
    # Social publishing: write, schedule and publish posts on the connected accounts
    class Social < Resource
      # The social accounts connected to the workspace
      # GET /social/accounts
      def list_social_accounts
        @client.request("GET", "/social/accounts")
      end

      # Every network a post can go to and what a post may contain on it
      # GET /social/platforms
      def list_social_platforms
        @client.request("GET", "/social/platforms")
      end

      # Which networks take a first comment or a thread, and the limits of a thread part
      # GET /social/capabilities
      def get_social_capabilities
        @client.request("GET", "/social/capabilities")
      end

      # The posts of the workspace, newest first
      # GET /social/posts
      # Query: limit, offset, status, product, from, to
      def list_social_posts(query = nil)
        @client.request("GET", "/social/posts", query: query)
      end

      # Create a post: a draft, a scheduled post, or published now
      # POST /social/posts
      def create_social_post(body)
        @client.request("POST", "/social/posts", body: body)
      end

      # One post with its outcome on each network
      # GET /social/posts/{id}
      def get_social_post(id)
        @client.request("GET", "/social/posts/#{e(id)}")
      end

      # Edit or (re)schedule a draft, scheduled or failed post
      # PATCH /social/posts/{id}
      def update_social_post(id, body)
        @client.request("PATCH", "/social/posts/#{e(id)}", body: body)
      end

      # Remove a post from the workspace
      # DELETE /social/posts/{id}
      def delete_social_post(id)
        @client.request("DELETE", "/social/posts/#{e(id)}")
      end

      # Publish a post now
      # POST /social/posts/{id}/publish
      def publish_social_post(id)
        @client.request("POST", "/social/posts/#{e(id)}/publish")
      end

      # Cancel a draft, scheduled or failed post
      # POST /social/posts/{id}/cancel
      def cancel_social_post(id)
        @client.request("POST", "/social/posts/#{e(id)}/cancel")
      end

      # What the networks report for a published post
      # GET /social/posts/{id}/metrics
      def get_social_post_metrics(id)
        @client.request("GET", "/social/posts/#{e(id)}/metrics")
      end

      # Followers and reach per account, and the posts that did best
      # GET /social/analytics
      # Query: from, to, account_id
      def get_social_analytics(query = nil)
        @client.request("GET", "/social/analytics", query: query)
      end

      # A link the person opens to connect a social account, an ad account or an app
      # POST /connect/handover
      def create_connect_handover(body)
        @client.request("POST", "/connect/handover", body: body)
      end

      # The newest connect links of the workspace
      # GET /connect/links
      # Query: limit, offset
      def list_connect_links(query = nil)
        @client.request("GET", "/connect/links", query: query)
      end

      # Make a single-use link where one of your users connects a social account
      # POST /connect/links
      def create_connect_link(body)
        @client.request("POST", "/connect/links", body: body)
      end

      # One connect link: its state, and the connected account once it completed
      # GET /connect/links/{id}
      def get_connect_link(id)
        @client.request("GET", "/connect/links/#{e(id)}")
      end

      # Revoke a connect link that has not finished
      # DELETE /connect/links/{id}
      def revoke_connect_link(id)
        @client.request("DELETE", "/connect/links/#{e(id)}")
      end
    end
  end
end
