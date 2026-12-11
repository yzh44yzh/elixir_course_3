defmodule BeTeam.Teams.Team do
  use Ecto.Schema
  import Ecto.Changeset

  require Logger

  alias BeTeam.Teams.Employee
  alias BeTeam.Teams.TeamType

  schema "teams" do
    field :name, :string
    field :description, :string

    belongs_to :team_type, TeamType, foreign_key: :type_id
    belongs_to :team_lead, Employee, foreign_key: :lead_id
    has_many :employees, Employee

    timestamps()
  end

  @doc false
  def changeset(team, attrs) do
    team
    |> cast(attrs, [:name, :type_id, :description, :lead_id])
    |> validate_required([:name, :type_id])
  end
end
