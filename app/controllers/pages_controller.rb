class PagesController < ApplicationController
  def home
    @statistics = Content.dashboard_stats
    @total_languages = Language.total_count
  end
end