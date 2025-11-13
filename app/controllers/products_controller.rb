# frozen_string_literal: true

# Handles product views
class ProductsController < ApplicationController
  def index
    @q = Product.includes(:currency_snapshots).ransack(params[:q])
    @products = @q.result(distinct: true).page(params[:page]).per(params[:per] || 25)
  end
end
