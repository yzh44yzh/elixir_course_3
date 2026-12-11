defmodule BeTeam.Zodiac.Zodiac do
  alias BeTeam.Zodiac.Sign

  # https://en.wikipedia.org/wiki/Astrological_sign

  @signs [
    %Sign{
      name: "Aries",
      gloss: "The Ram",
      symbol: "♈︎",
      date_from: ~D[0000-03-21],
      date_to: ~D[0000-04-20]
    },
    %Sign{
      name: "Taurus",
      gloss: "The Bull",
      symbol: "♉︎",
      date_from: ~D[0000-04-21],
      date_to: ~D[0000-05-21]
    },
    %Sign{
      name: "Gemini",
      gloss: "The Twins",
      symbol: "♊︎",
      date_from: ~D[0000-05-22],
      date_to: ~D[0000-06-21]
    },
    %Sign{
      name: "Cancer",
      gloss: "The Crab",
      symbol: "♋︎",
      date_from: ~D[0000-06-22],
      date_to: ~D[0000-07-23]
    },
    %Sign{
      name: "Leo",
      gloss: "The Lion",
      symbol: "♌︎",
      date_from: ~D[0000-07-24],
      date_to: ~D[0000-08-23]
    },
    %Sign{
      name: "Virgo",
      gloss: "The Maiden",
      symbol: "♍︎",
      date_from: ~D[0000-08-24],
      date_to: ~D[0000-09-23]
    },
    %Sign{
      name: "Libra",
      gloss: "The Scales",
      symbol: "♎︎",
      date_from: ~D[0000-09-24],
      date_to: ~D[0000-10-23]
    },
    %Sign{
      name: "Scorpio",
      gloss: "The Scorpion",
      symbol: "♏︎",
      date_from: ~D[0000-10-24],
      date_to: ~D[0000-11-22]
    },
    %Sign{
      name: "Sagittarius",
      gloss: "The Archer (Centaur)",
      symbol: "♐︎",
      date_from: ~D[0000-11-23],
      date_to: ~D[0000-12-21]
    },
    %Sign{
      name: "Capricorn",
      gloss: "The Goat",
      symbol: "♑︎",
      date_from: ~D[0000-12-22],
      date_to: ~D[0001-01-20]
    },
    %Sign{
      name: "Aquarius",
      gloss: "The Water-bearer",
      symbol: "♒︎",
      date_from: ~D[0000-01-21],
      date_to: ~D[0000-02-19]
    },
    %Sign{
      name: "Pisces",
      gloss: "The Fish",
      symbol: "♓︎",
      date_from: ~D[0000-02-20],
      date_to: ~D[0000-03-20]
    }
  ]

  @spec get_sign(Date.t()) :: Sign.t()
  def get_sign(date) do
    Enum.reduce(@signs, :unknown, fn sign, acc ->
      if sign?(date, sign), do: sign, else: acc
    end)
  end

  @spec sign?(Date.t(), Sign.t()) :: boolean()
  def sign?(date, sign) do
    d = Date.new!(0, date.month, date.day)

    # Capricorn case
    d =
      if Date.compare(d, ~D[0000-01-21]) == :lt do
        Date.new!(1, date.month, date.day)
      else
        d
      end

    case {Date.compare(d, sign.date_from), Date.compare(d, sign.date_to)} do
      {:eq, :lt} -> true
      {:gt, :lt} -> true
      {:gt, :eq} -> true
      _ -> false
    end
  end
end
