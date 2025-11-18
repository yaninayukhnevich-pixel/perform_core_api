Rails.application.routes.draw do
  scope :api do
    scope :v1 do
      namespace :identity do
        resources :users, only: [:index, :show]
      end

      namespace :hr do
        resources :employees do
          resources :goals
          resources :competencies
          resources :reviews do
            resources :steps
          end
        end
        resources :departments
      end

      namespace :reviews do
        resources :workflows, only: [:index, :show]
        resources :templates
        resources :steps, only: [] do
          member do
            post :complete
          end
        end
        resources :assignments
      end

      namespace :identity do
        resources :roles
        resources :permissions
        resources :users do
          resources :steps
          resources :session
        end
        resources :assignments
      end

      namespace :integrations do
        post :webhooks, to: "webhooks#receive"
      end

      namespace :admin do
        resources :feature_flags
        resources :audit_logs
      end
    end
  end
end
