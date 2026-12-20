# frozen_string_literal: true

require "rails_helper"
require "rails_trace_viewer/route_resolver"

RSpec.describe RailsTraceViewer::RouteResolver do
  describe ".resolve" do
    let(:routes) { ActionDispatch::Routing::RouteSet.new }

    before do
      stub_const("BooksController", Class.new(ActionController::Base) do
        def show; end
      end)
      routes.draw { get "/books/:id", to: "books#show", as: :book }
      allow(Rails).to receive(:application).and_return(double(routes: routes))
    end

    it "resolves a named route and preserves the request verb and path" do
      expect(described_class.resolve("/books/42", "GET")).to eq(
        name: "book", verb: "GET", path: "/books/42"
      )
    end

    it "returns the fallback for an unknown route" do
      expect(described_class.resolve("/missing", "POST")).to eq(
        name: "(unrecognized)", verb: "POST", path: "/missing"
      )
    end
  end
end
