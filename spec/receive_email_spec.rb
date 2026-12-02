RSpec.describe "ReceiveEmailTest" do
  let(:email_json) do
    <<~JSON
      {
        "email": "eddie@eddie.com",
        "subject": "Test email subject in here",
        "body": "Simple text email body"
      }
    JSON
  end

  let(:response) { @response }

  it "acceptsAnEmailRequest" do
    when_the_email_is_posted

    then_the_response_is_no_content
    then_the_response_is_json
  end

  def when_the_email_is_posted
    @response = send_through_proxy(:post, body: email_json)
  end

  def then_the_response_is_no_content
    expect(response.code).to eq("204")
  end

  def then_the_response_is_json
    expect(response["content-type"]).to include("application/json")
  end
end
