defmodule BeTeam.Requests.Request do
  use Ecto.Schema
  import Ecto.Changeset

  alias BeTeam.Teams.Employee
  alias BeTeam.Requests.RequestType
  alias BeTeam.Requests.RequestStatus

  @all_attributes [:sender_id, :receiver_id, :type, :status, :from_date, :num_days, :message]
  @required_attributes [:sender_id, :receiver_id, :type, :status, :from_date, :message]

  schema "requests" do
    field :type, :string
    field :status, :string
    field :from_date, :date
    field :num_days, :integer
    field :message, :string

    belongs_to :sender, Employee, foreign_key: :sender_id
    belongs_to :receiver, Employee, foreign_key: :receiver_id

    timestamps()
  end

  @doc false
  def empty_changeset(request) do
    default_attrs = %{
      "sender_id" => nil,
      "receiver_id" => nil,
      "type" => nil,
      "status" => "initial",
      "from_date" => nil,
      "num_days" => nil,
      "message" => nil
    }

    request
    |> cast(default_attrs, @all_attributes)
  end

  def changeset(request, attrs) do
    request
    |> cast(attrs, @all_attributes)
    |> validate_required(@required_attributes)
    |> validate_status()
    |> validate_type()
    |> validate_num_days()
  end

  def update_changeset(request, attrs) do
    request
    |> cast(attrs, [:from_date, :num_days, :message])
    |> validate_required([:from_date, :message])
    |> validate_num_days(request.type)
  end

  def validate_status(cs) do
    if RequestStatus.valid?(cs.changes[:status]) do
      cs
    else
      Ecto.Changeset.add_error(cs, :status, "invalid status")
    end
  end

  def validate_type(cs) do
    if RequestType.valid?(cs.changes[:type]) do
      cs
    else
      Ecto.Changeset.add_error(cs, :type, "invalid type")
    end
  end

  def validate_num_days(cs) do
    case cs.changes do
      %{type: "vacation", num_days: num_days} when is_integer(num_days) and num_days > 0 ->
        cs

      %{type: "vacation"} ->
        Ecto.Changeset.add_error(cs, :num_days, "Num Days should be more than 0")

      _ ->
        cs
    end
  end

  def validate_num_days(cs, "vacation") do
    case cs.changes do
      %{num_days: num_days} when is_integer(num_days) and num_days > 0 ->
        cs

      _ ->
        Ecto.Changeset.add_error(cs, :num_days, "Num Days should be more than 0")
    end
  end

  def validate_num_days(cs, _), do: cs
end
