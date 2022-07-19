module Admins
  class CountriesController < BaseController
    before_action :set_country, only: [:edit, :update, :destroy]

    def index
      @countries = Country.all
    end

    def new
      @country = Country.new
    end

    def create
      @country = Country.new({
        name: params[:country][:name],
        hidden_demographics: hidden_demographics
      })

      if @country.save
        redirect_to admins_countries_path, notice: 'Country created'
      else
        render :new
      end
    end

    def edit
    end

    def update
      @country.name = params[:country][:name]
      @country.hidden_demographics = hidden_demographics
      if @country.save
        redirect_to admins_countries_path, notice: 'Country updated'
      else
        render :edit
      end
    end

    def destroy
      @country.destroy
      redirect_to admins_countries_path, notice: 'Country deleted'
    end

    private

    def set_country
      @country = Country.find(params[:id])
    end

    def country_params
      params.require(:country).permit(:name)
    end

    def hidden_demographics
      params[:country][:hidden_demographics]
        .split(',')
        .map(&:strip)
        .map(&:downcase)
    end
  end
end
