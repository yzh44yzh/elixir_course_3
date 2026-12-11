defmodule BeTeamWeb.RequestHTML do
  use BeTeamWeb, :html

  embed_templates "request_html/*"

  attr :allow_edit, :boolean, default: false
  attr :allow_approve, :boolean, default: false
  def show(assigns)
end
