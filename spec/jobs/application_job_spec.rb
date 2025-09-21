require 'rails_helper'

RSpec.describe ApplicationJob, type: :job do
  describe 'job configuration' do
    it 'has default queue name configured' do
      expect(ApplicationJob.queue_name).to be_present
    end
  end
end