module EmployeeResultsHelper
  def comparison_type(is_comparison)
    is_comparison ? 'comparison' : 'single'
  end
end
