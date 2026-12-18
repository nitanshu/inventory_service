class InventoryItemsController < ApplicationController
  def index
    render json: InventoryItem.all
  end

  def show
    item = InventoryItem.find_by(id: params[:id])
    if item
      render json: item
    else
      render json: { error: "InventoryItem not found" }, status: :not_found
    end
  end
end
