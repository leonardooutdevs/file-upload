# frozen_string_literal: true

require 'swagger_helper'
require 'rails_helper'

RSpec.describe 'Products', type: :request do
  # Define the path for the /api/v1/products endpoint
  path '/api/v1/products' do
    # Documentation for the GET /api/v1/products (index) endpoint
    get 'Gets the list of products' do
      tags 'Products'
      produces 'application/json'

      before { create(:product) }

      response '200', 'products successfully listed' do
        schema type: :object, properties: {
          data: {
            type: :array,
            items: {
              type: :object,
              properties: {
                id: { type: :integer },
                name: { type: :string },
                sku: { type: :string },
                price: { type: :string },
                expiration_date: { type: :string },
                upload_id: { type: :integer },
                created_at: { type: :string },
                updated_at: { type: :string },
                currency_snapshots: {
                  type: :array,
                  items: {
                    type: :object,
                    properties: {
                      id: { type: :integer },
                      currency_code: { type: :string },
                      rate: { type: :string },
                      base_currency: { type: :string }
                    }
                  }
                }
              },
              required: %w[id name sku price expiration_date upload_id created_at updated_at currency_snapshots]
            }
          }
        }
        # Response example for the Swagger UI
        example 'application/json', 'Example response for multiple products', {
          data: [
            {
              id: 1,
              name: 'Product 1',
              sku: 'SKU1',
              price: '100.00',
              expiration_date: '2025-12-31',
              upload_id: 1,
              created_at: '2025-11-13T12:00:00.000Z',
              updated_at: '2025-11-13T12:00:00.000Z',
              currency_snapshots: [
                {
                  id: 1,
                  currency_code: 'USD',
                  rate: '1.00',
                  base_currency: 'USD'
                }
              ]
            }
          ]
        }

        run_test!
      end
    end
  end
end
