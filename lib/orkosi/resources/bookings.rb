# Generated from the Orkosi public API by scripts/public-sdk in the Orkosi platform repository. Do not edit.
# frozen_string_literal: true

module Orkosi
  module Resources
    # The appointment book of a product: services, team, free times, appointments and clients
    class Bookings < Resource
      # The services that can be booked
      # GET /bookings/services
      # Query: product_id
      def list_booking_services(query = nil)
        @client.request("GET", "/bookings/services", query: query)
      end

      # The team members that can be given an appointment
      # GET /bookings/staff
      # Query: product_id
      def list_booking_staff(query = nil)
        @client.request("GET", "/bookings/staff", query: query)
      end

      # The free times of a service, day by day
      # GET /bookings/availability
      # Query: product_id, service_id, staff_id, from, days
      def get_booking_availability(query = nil)
        @client.request("GET", "/bookings/availability", query: query)
      end

      # The appointments, by start time
      # GET /bookings/appointments
      # Query: product_id, from, to, status, staff_id, include_cancelled, limit, offset
      def list_booking_appointments(query = nil)
        @client.request("GET", "/bookings/appointments", query: query)
      end

      # Book a client into a free time
      # POST /bookings/appointments
      # Query: product_id
      def create_booking_appointment(body, query = nil)
        @client.request("POST", "/bookings/appointments", body: body, query: query)
      end

      # One appointment, by its id or its reference code
      # GET /bookings/appointments/{id}
      # Query: product_id
      def get_booking_appointment(id, query = nil)
        @client.request("GET", "/bookings/appointments/#{e(id)}", query: query)
      end

      # Move an appointment, hand it to someone else, mark it or edit its note
      # PATCH /bookings/appointments/{id}
      # Query: product_id
      def update_booking_appointment(id, body, query = nil)
        @client.request("PATCH", "/bookings/appointments/#{e(id)}", body: body, query: query)
      end

      # Cancel an appointment
      # POST /bookings/appointments/{id}/cancel
      # Query: product_id
      def cancel_booking_appointment(id, body, query = nil)
        @client.request("POST", "/bookings/appointments/#{e(id)}/cancel", body: body, query: query)
      end

      # The clients of the business, by name
      # GET /bookings/clients
      # Query: product_id, q, limit, offset
      def list_booking_clients(query = nil)
        @client.request("GET", "/bookings/clients", query: query)
      end
    end
  end
end
