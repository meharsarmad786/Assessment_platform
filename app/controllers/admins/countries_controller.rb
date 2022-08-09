# For admins to manage countries, which are used to decide which demographics
# are not shown to employees when submitting their assessment, for legal
# reasons.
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
      @country = Country.new(country_params)
      @country.hidden_demographics = hidden_demographics

      if @country.save
        redirect_to admins_countries_path, notice: 'Country created'
      else
        render :new
      end
    end

    def edit
    end

    def update
      @country.assign_attributes(country_params)
      @country.hidden_demographics = hidden_demographics
      if @country.save
        redirect_to admins_countries_path, notice: 'Country updated'
      else
        render :edit
      end
    end

    def destroy
      if @country.destroy
        flash[:notice] = 'Country deleted'
      else
        flash[:alert] = @country.errors.full_messages.to_sentence.presence || 'Something went wrong'
      end
      redirect_to admins_countries_path
    end

    private

    def country_params
      params.require(:country).permit(:name, :position)
    end

    def set_country
      @country = Country.find(params[:id])
    end

    # Internal: Transform the comma-separated list of hidden demographics
    # input by the admin into an array we can save in the database. The reverse
    # of Country#hidden_demographics_str.
    def hidden_demographics
      params[:country][:hidden_demographics]
        .split(',')
        .map(&:strip)
        .map(&:downcase)
    end
  end
end
