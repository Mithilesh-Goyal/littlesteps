RSpec.configure do |c|
  c.include FactoryBot::Syntax::Methods
  c.include Devise::Test::IntegrationHelpers, type: :request
  c.include ActiveJob::TestHelper
  c.before { ActiveJob::Base.queue_adapter = :test }
end
