defmodule BeTeam.Requests.RequestStatus do
  @valid_types ["initial", "approved", "declined", "finished"]

  def valid?(type) do
    type in @valid_types
  end
end
