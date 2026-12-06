# Generated from the Orkosi public API by scripts/public-sdk in the Orkosi platform repository. Do not edit.
# frozen_string_literal: true

module Orkosi
  module Resources
    # Work orders on a product; Orkosi builds them
    class Tasks < Resource
      # List tasks
      # GET /tasks
      # Query: limit, offset, status, priority, product_id, assignee
      def list_tasks(query = nil)
        @client.request("GET", "/tasks", query: query)
      end

      # Create a task on a product
      # POST /tasks
      def create_task(body)
        @client.request("POST", "/tasks", body: body)
      end

      # Get a task
      # GET /tasks/{id}
      def get_task(id)
        @client.request("GET", "/tasks/#{e(id)}")
      end

      # Update a task
      # PATCH /tasks/{id}
      def update_task(id, body)
        @client.request("PATCH", "/tasks/#{e(id)}", body: body)
      end

      # Cancel a task (status cancelled)
      # DELETE /tasks/{id}
      def cancel_task(id)
        @client.request("DELETE", "/tasks/#{e(id)}")
      end

      # Approve, reject or answer a task that waits for the person
      # POST /tasks/{id}/decide
      def decide_task(id, body)
        @client.request("POST", "/tasks/#{e(id)}/decide", body: body)
      end

      # The task report as Markdown
      # GET /tasks/{id}/report
      def get_task_report(id)
        @client.request("GET", "/tasks/#{e(id)}/report")
      end
    end
  end
end
