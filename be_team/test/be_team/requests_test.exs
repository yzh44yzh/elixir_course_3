defmodule BeTeam.RequestsTest do
  use BeTeam.DataCase

  alias BeTeam.Requests

  describe "requests" do
    alias BeTeam.Requests.Request

    import BeTeam.RequestsFixtures
    import BeTeam.TeamsFixtures

    @invalid_attrs %{
      "request" => %{
        "message" => nil,
        "receiver_id" => nil,
        "type" => "day_off"
      }
    }

    setup do
      sender = employee_fixture()
      receiver = employee_fixture()

      %{
        sender_id: sender.id,
        receiver_id: receiver.id
      }
    end

    test "list_requests/0 returns all requests", state do
      request =
        request_fixture(
          state.sender_id,
          %{
            "receiver_id" => state.receiver_id
          }
        )

      assert Requests.list_requests() == [request]
    end

    test "requests from me", state do
      request_fixture(
        state.sender_id,
        %{
          "message" => "1",
          "receiver_id" => state.receiver_id
        }
      )

      request_fixture(
        state.sender_id,
        %{
          "message" => "2",
          "receiver_id" => state.receiver_id
        }
      )

      messages =
        Requests.list_requests_by_sender(state.sender_id)
        |> Enum.map(& &1.message)
        |> Enum.sort()

      assert messages == ["1", "2"]

      assert Requests.list_requests_by_sender(state.receiver_id) == []
    end

    test "requests to me", state do
      request_fixture(
        state.sender_id,
        %{
          "message" => "1",
          "receiver_id" => state.receiver_id
        }
      )

      request_fixture(
        state.sender_id,
        %{
          "message" => "2",
          "receiver_id" => state.receiver_id
        }
      )

      messages =
        Requests.list_requests_by_receiver(state.receiver_id)
        |> Enum.map(& &1.message)
        |> Enum.sort()

      assert messages == ["1", "2"]

      assert Requests.list_requests_by_receiver(state.sender_id) == []
    end

    test "get_request!/1 returns the request with given id", state do
      request =
        request_fixture(
          state.sender_id,
          %{
            "receiver_id" => state.receiver_id
          }
        )

      assert Requests.get_request!(request.id) == request
    end

    test "create_request/1 with valid data creates a request", state do
      valid_attrs = %{
        "request" => %{
          "message" => "some message",
          "receiver_id" => state.receiver_id,
          "type" => "sick_day",
          "from_date" => DateTime.utc_now() |> DateTime.to_iso8601()
        }
      }

      assert {:ok, %Request{} = request} =
               Requests.create_request(valid_attrs, state.sender_id)

      assert request.message == "some message"
      assert request.receiver_id == state.receiver_id
      assert request.sender_id == state.sender_id
      assert request.status == "initial"
      assert request.type == "sick_day"
    end

    test "create_request/1 with invalid data returns error changeset", state do
      assert {:error, %Ecto.Changeset{}} =
               Requests.create_request(@invalid_attrs, state.sender_id)
    end

    test "update_request/2 with valid data updates the request", state do
      request =
        request_fixture(
          state.sender_id,
          %{
            "receiver_id" => state.receiver_id
          }
        )

      update_attrs = %{
        "message" => "some updated message",
        "receiver_id" => state.receiver_id
      }

      assert {:ok, %Request{} = request} = Requests.update_request(request, update_attrs)
      assert request.message == "some updated message"
      assert request.receiver_id == state.receiver_id
      assert request.sender_id == state.sender_id
      assert request.status == "initial"
      assert request.type == "day_off"
    end

    test "update_request/2 with invalid data returns error changeset", state do
      request =
        request_fixture(
          state.sender_id,
          %{
            "receiver_id" => state.receiver_id
          }
        )

      assert {:error, %Ecto.Changeset{}} = Requests.update_request(request, %{message: nil})
      assert request == Requests.get_request!(request.id)
    end

    test "delete_request/1 deletes the request", state do
      request =
        request_fixture(
          state.sender_id,
          %{
            "receiver_id" => state.receiver_id
          }
        )

      assert {:ok, %Request{}} = Requests.delete_request(request)
      assert_raise Ecto.NoResultsError, fn -> Requests.get_request!(request.id) end
    end

    test "change_request/1 returns a request changeset", state do
      request =
        request_fixture(
          state.sender_id,
          %{
            "receiver_id" => state.receiver_id
          }
        )

      assert %Ecto.Changeset{} = Requests.change_request(request)
    end
  end
end
