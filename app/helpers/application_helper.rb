module ApplicationHelper
  include Pagy::Frontend

  def pagy_nav_if_needed(pagy)
    return "" if pagy.pages <= 1

    pagy_nav(pagy)
  end

  def body_css_class
    if devise_controller?
      "auth-page"
    elsif user_signed_in?
      "app-page"
    else
      "landing-page"
    end
  end

  def nav_link_class(path)
    classes = ["menu-link"]
    classes << "active" if current_page?(path)
    classes.join(" ")
  end
end
