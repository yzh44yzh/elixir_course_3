defmodule BeTeam.RequestsFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `BeTeam.Requests` context.
  """

  @doc """
  Generate a request.
  """
  def request_fixture(sender_id, attrs \\ %{}) do
    {:ok, request} =
      attrs
      |> Enum.into(%{
        "message" => "some message",
        "receiver_id" => 42,
        "type" => "day_off",
        "from_date" => DateTime.utc_now()
      })
      |> then(fn attrs -> %{"request" => attrs} end)
      |> BeTeam.Requests.create_request(sender_id)

    request
  end
end
