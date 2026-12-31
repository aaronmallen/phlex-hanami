# frozen_string_literal: true

# The security-relevant part of the gem: marking Hanami's SafeStrings as trusted must not make
# anything else trusted.
RSpec.describe "escaping user-supplied strings", type: :request do
  before { get "/posts/-/escaping" }

  it "escapes a string rendered as text" do
    expect(last_response.body)
      .to include(%(<p id="plain">&lt;script&gt;alert(&quot;xss&quot;)&lt;/script&gt;</p>))
  end

  it "escapes a string interpolated into a translation" do
    expect(last_response.body).to include(%(<p id="interpolated">Hello &lt;script&gt;))
  end

  it "never emits a script tag in element content" do
    expect(last_response.body).not_to match(/>\s*<script>/)
  end

  it "does not make ordinary Strings safe" do
    dangerous = "<script>"

    expect(dangerous).not_to be_a(Phlex::SGML::SafeObject)
  end

  # The quote is what could break out of an attribute. Phlex 2.4.2 and later also escape `<` and `>`
  # there and earlier releases do not, so this accepts either.
  it "escapes the quotes that could break out of an attribute" do
    expect(last_response.body).to match(/title="[^"]*alert\(&quot;xss&quot;\)[^"]*"/)
  end
end
