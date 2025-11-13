# frozen_string_literal: true

require 'rails_helper'

RSpec.configure do |config|
  # Specify a root folder where Swagger JSON files are generated
  # NOTE: If you're using the rswag-api to serve API descriptions, you'll need
  # to ensure that it's configured to serve Swagger from the same folder
  config.openapi_root = Rails.root.join('swagger').to_s

  # Define one or more Swagger documents and provide global metadata for each one
  # When you run the 'rswag:specs:swaggerize' rake task, the complete Swagger will
  # be generated at the provided relative path under openapi_root
  # By default, the operations defined in spec files are added to the first
  # document below. You can override this behavior by adding a openapi_spec tag to the
  # the root example_group in your specs, e.g. describe '...', openapi_spec: 'v2/swagger.json'
  config.openapi_specs = {
    'v1/swagger.yaml' => {
      openapi: '3.0.1',
      info: {
        title: 'API V1',
        version: 'v1',
        description: <<~DESC
          REST API for Products Management - Upload CSV files and manage product listings with currency conversions.

          ---

          ## Search & Filtering

          All list endpoints support powerful search and filtering capabilities powered by Ransack.#{' '}
          Use these suffixes with field names in query parameters: `q[field_name_suffix]`

          ### Text Search:
          - `_cont`: Contains text (case insensitive) - Example: `q[name_cont]=Product`
          - `_start`: Starts with text - Example: `q[name_start]=Apple`
          - `_end`: Ends with text - Example: `q[sku_end]=123`
          - `_eq`: Exact match - Example: `q[sku_eq]=SKU123456`

          ### Numeric Comparison:
          - `_eq`: Equals - Example: `q[price_eq]=100`
          - `_gt`: Greater than - Example: `q[price_gt]=50`
          - `_gteq`: Greater than or equal - Example: `q[price_gteq]=50`
          - `_lt`: Less than - Example: `q[price_lt]=200`
          - `_lteq`: Less than or equal - Example: `q[price_lteq]=200`

          ### Date Comparison:
          - `_eq`: Exact date - Example: `q[expiration_date_eq]=2025-12-31`
          - `_gteq`: On or after date - Example: `q[expiration_date_gteq]=2025-01-01`
          - `_lteq`: On or before date - Example: `q[expiration_date_lteq]=2025-12-31`

          ### Sorting:
          Use `q[s]` parameter to sort results:
          - Sort ascending: `q[s]=name asc`
          - Sort descending: `q[s]=price desc`
          - Available sort fields: `name`, `price`, `expiration_date`, `sku`, `created_at`

          ### Pagination (Products endpoint):
          - `page`: Page number (default: 1)
          - `per`: Items per page (default: 25, options: 25, 50, 100)

          ### Combining Filters:
          Multiple filters use AND logic:
          - Example: `q[name_cont]=Apple&q[price_gteq]=10&q[price_lteq]=50&q[s]=name+asc`
          - This returns products with "Apple" in name, price between 10-50, sorted by name

          ### Available Filters for Products:
          - **name**: Product name (text search)
          - **sku**: Stock Keeping Unit code (text search)
          - **price**: Product price (numeric comparison)
          - **expiration_date**: Product expiration date (date comparison)
          - **upload_id**: Related upload ID (exact match)
          - **created_at**: Creation date (date comparison)
          - **updated_at**: Last update date (date comparison)

          ---

          ## Examples:

          **Find products expiring soon:**
          ```
          GET /api/v1/products?q[expiration_date_gteq]=2025-11-01&q[expiration_date_lteq]=2025-12-31&q[s]=expiration_date+asc
          ```

          **Find products by name and price range:**
          ```
          GET /api/v1/products?q[name_cont]=Laptop&q[price_gteq]=500&q[price_lteq]=2000
          ```

          **Search by SKU pattern:**
          ```
          GET /api/v1/products?q[sku_cont]=ABC
          ```
        DESC
      },
      paths: {},
      servers: [
        {
          url: 'http://{defaultHost}',
          variables: {
            defaultHost: {
              default: 'localhost:3000'
            }
          }
        }
      ]
    }
  }

  # Specify the format of the output Swagger file when running 'rswag:specs:swaggerize'.
  # The openapi_specs configuration option has the filename including format in
  # the key, this may want to be changed to avoid putting yaml in json files.
  # Defaults to json. Accepts ':json' and ':yaml'.
  config.openapi_format = :yaml
end
