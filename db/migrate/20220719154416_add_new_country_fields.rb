class AddNewCountryFields < ActiveRecord::Migration[6.1]
  class Country < ApplicationRecord; end

  class Location < ApplicationRecord; end

  def up
    add_reference :locations, :country
    add_reference :assessments, :country

    # Now make sure every location has a country. UK has no hidden demographics
    united_kingdom = Country.find_or_create_by!(name: 'United Kingdom')
    Location.update_all(country_id: united_kingdom.id)

    # And any assessments that don't have locations
    Assessment
      .left_outer_joins(:locations)
      .where(locations: { id: nil })
      .update_all(country_id: united_kingdom.id)

    # Now make Location#country_id a required field
    change_column_null :locations, :country_id, false
  end

  def down
    remove_reference :locations, :country
    remove_reference :assessments, :country
  end
end
