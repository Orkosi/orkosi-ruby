# Generated from the Orkosi public API by scripts/public-sdk in the Orkosi platform repository. Do not edit.
# frozen_string_literal: true

require_relative "resource"
require_relative "resources/account"
require_relative "resources/products"
require_relative "resources/tasks"
require_relative "resources/agents"
require_relative "resources/templates"
require_relative "resources/companies"
require_relative "resources/protocols"
require_relative "resources/runs"
require_relative "resources/billing"
require_relative "resources/workspace"
require_relative "resources/tools"
require_relative "resources/social"
require_relative "resources/ads"
require_relative "resources/radar"
require_relative "resources/bookings"
require_relative "resources/mcp"
require_relative "resources/meta"

module Orkosi
  # The areas of the API. Orkosi::Client includes this module: one reader per area, one method per route.
  module Resources
    AREAS = %i[
      account products tasks agents templates companies protocols runs billing workspace tools social ads radar
      bookings mcp meta
    ].freeze

    # Sign up and identity
    # @return [Orkosi::Resources::Account]
    attr_reader :account

    # The products (apps, sites, SaaS) of the workspace
    # @return [Orkosi::Resources::Products]
    attr_reader :products

    # Work orders on a product; Orkosi builds them
    # @return [Orkosi::Resources::Tasks]
    attr_reader :tasks

    # agents
    # @return [Orkosi::Resources::Agents]
    attr_reader :agents

    # templates
    # @return [Orkosi::Resources::Templates]
    attr_reader :templates

    # companies
    # @return [Orkosi::Resources::Companies]
    attr_reader :companies

    # protocols
    # @return [Orkosi::Resources::Protocols]
    attr_reader :protocols

    # runs
    # @return [Orkosi::Resources::Runs]
    attr_reader :runs

    # billing
    # @return [Orkosi::Resources::Billing]
    attr_reader :billing

    # The actions of the Orkosi assistant, for an assistant you bring
    # @return [Orkosi::Resources::Workspace]
    attr_reader :workspace

    # Free utilities that run without credits: SEO, text, data, developer, business
    # @return [Orkosi::Resources::Tools]
    attr_reader :tools

    # Social publishing: write, schedule and publish posts on the connected accounts
    # @return [Orkosi::Resources::Social]
    attr_reader :social

    # Ads: campaigns, ad sets, ads and creatives, put live on Meta
    # @return [Orkosi::Resources::Ads]
    attr_reader :ads

    # Brand radar: what is said about a business on the web, Reddit, X and elsewhere, which mentions are harmful,
    # and who is behind each website
    # @return [Orkosi::Resources::Radar]
    attr_reader :radar

    # The appointment book of a product: services, team, free times, appointments and clients
    # @return [Orkosi::Resources::Bookings]
    attr_reader :bookings

    # Model Context Protocol transport
    # @return [Orkosi::Resources::Mcp]
    attr_reader :mcp

    # meta
    # @return [Orkosi::Resources::Meta]
    attr_reader :meta

    private

    def attach_resources
      @account = Account.new(self)
      @products = Products.new(self)
      @tasks = Tasks.new(self)
      @agents = Agents.new(self)
      @templates = Templates.new(self)
      @companies = Companies.new(self)
      @protocols = Protocols.new(self)
      @runs = Runs.new(self)
      @billing = Billing.new(self)
      @workspace = Workspace.new(self)
      @tools = Tools.new(self)
      @social = Social.new(self)
      @ads = Ads.new(self)
      @radar = Radar.new(self)
      @bookings = Bookings.new(self)
      @mcp = Mcp.new(self)
      @meta = Meta.new(self)
    end
  end
end
