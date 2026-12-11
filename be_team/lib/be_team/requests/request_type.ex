defmodule BeTeam.Requests.RequestType do
  @valid_types ["vacation", "day_off", "sick_day"]

  def valid?(type) do
    type in @valid_types
  end

  def list_request_types_for_select do
    [
      {"Vacation", "vacation"},
      {"Day Off", "day_off"},
      {"Sick Day", "sick_day"}
    ]
  end
end
