defmodule BeTeam.Zodiac.Sign do
  @type t() :: %__MODULE__{
          name: String.t(),
          gloss: String.t(),
          symbol: String.t(),
          date_from: Date.t(),
          date_from: Date.t()
        }

  defstruct [:name, :gloss, :symbol, :date_from, :date_to]
end
