defmodule BeTeam.Zodiac.ZodiacTest do
  use BeTeam.DataCase

  alias BeTeam.Zodiac.{Zodiac, Sign}

  @aries %Sign{
    name: "Aries",
    gloss: "The Ram",
    symbol: "♈︎",
    date_from: ~D[0000-03-21],
    date_to: ~D[0000-04-20]
  }

  @virgo %Sign{
    name: "Virgo",
    gloss: "The Maiden",
    symbol: "♍︎",
    date_from: ~D[0000-08-24],
    date_to: ~D[0000-09-23]
  }

  @aquarius %Sign{
    name: "Aquarius",
    gloss: "The Water-bearer",
    symbol: "♒︎",
    date_from: ~D[0000-01-21],
    date_to: ~D[0000-02-19]
  }

  @capricorn %Sign{
    name: "Capricorn",
    gloss: "The Goat",
    symbol: "♑︎",
    date_from: ~D[0000-12-22],
    date_to: ~D[0001-01-20]
  }

  describe "get sign" do
    test "sign?/2 returns true when proper date" do
      assert Zodiac.sign?(~D[2010-04-15], @aries)
      assert Zodiac.sign?(~D[2010-08-26], @virgo)
      assert Zodiac.sign?(~D[2010-02-03], @aquarius)
    end

    test "sign?/2 returns true when date is on range borders" do
      assert Zodiac.sign?(~D[2010-03-21], @aries)
      assert Zodiac.sign?(~D[2010-09-23], @virgo)
      assert Zodiac.sign?(~D[2010-01-21], @aquarius)
      assert Zodiac.sign?(~D[2010-02-19], @aquarius)
    end

    test "sign?/2 returns false when date is out of range" do
      assert not Zodiac.sign?(~D[2010-01-20], @aries)
      assert not Zodiac.sign?(~D[2010-03-20], @aries)
      assert not Zodiac.sign?(~D[2010-04-21], @aries)
      assert not Zodiac.sign?(~D[2010-05-21], @aries)

      assert not Zodiac.sign?(~D[2010-08-23], @virgo)
      assert not Zodiac.sign?(~D[2010-09-24], @virgo)

      assert not Zodiac.sign?(~D[2010-01-15], @aquarius)
      assert not Zodiac.sign?(~D[2010-02-25], @aquarius)
    end

    test "get_sign/1 return valid sign" do
      assert Zodiac.get_sign(~D[2010-04-15]) == @aries
      assert Zodiac.get_sign(~D[2010-08-26]) == @virgo
      assert Zodiac.get_sign(~D[2010-02-03]) == @aquarius
      assert Zodiac.get_sign(~D[2010-03-21]) == @aries
      assert Zodiac.get_sign(~D[2010-09-23]) == @virgo
      assert Zodiac.get_sign(~D[2010-01-21]) == @aquarius
      assert Zodiac.get_sign(~D[2010-02-19]) == @aquarius
    end

    test "sign?/2 for capricorn returns valid results" do
      assert not Zodiac.sign?(~D[2010-12-21], @capricorn)
      assert Zodiac.sign?(~D[2010-12-22], @capricorn)
      assert Zodiac.sign?(~D[2010-12-31], @capricorn)
      assert Zodiac.sign?(~D[2010-01-01], @capricorn)
      assert Zodiac.sign?(~D[2010-01-10], @capricorn)
      assert not Zodiac.sign?(~D[2010-01-21], @capricorn)
    end

    test "get_sign/1 for capricorn returns valid results" do
      assert Zodiac.get_sign(~D[2010-12-10]) != @capricorn
      assert Zodiac.get_sign(~D[2010-12-20]) != @capricorn
      assert Zodiac.get_sign(~D[2010-12-21]) != @capricorn
      assert Zodiac.get_sign(~D[2010-12-22]) == @capricorn
      assert Zodiac.get_sign(~D[2010-12-30]) == @capricorn
      assert Zodiac.get_sign(~D[2010-12-31]) == @capricorn
      assert Zodiac.get_sign(~D[2010-01-01]) == @capricorn
      assert Zodiac.get_sign(~D[2010-01-02]) == @capricorn
      assert Zodiac.get_sign(~D[2010-01-05]) == @capricorn
      assert Zodiac.get_sign(~D[2010-01-10]) == @capricorn
      assert Zodiac.get_sign(~D[2010-01-20]) == @capricorn
      assert Zodiac.get_sign(~D[2010-01-21]) != @capricorn
      assert Zodiac.get_sign(~D[2010-01-22]) != @capricorn
      assert Zodiac.get_sign(~D[2010-02-22]) != @capricorn
    end

    test "get_sign/1 always returns Sign" do
      Date.range(~D[2000-01-01], ~D[2000-12-31])
      |> Enum.each(fn date ->
        if Zodiac.get_sign(date) == :unknown do
          raise "invalid result for #{inspect(date)}"
        end
      end)
    end
  end
end
