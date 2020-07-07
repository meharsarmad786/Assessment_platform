# For controller tests! Untested with anything else.
def sign_in_employee(employee)
  session[:current_employee_id] = employee.id
end
