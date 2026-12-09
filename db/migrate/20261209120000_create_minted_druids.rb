# frozen_string_literal: true

class CreateMintedDruids < ActiveRecord::Migration[8.1]
  def change
    create_table :minted_druids, id: false do |t|
      t.string :druid, null: false, primary_key: true
      t.datetime :created_at, null: false
    end
  end
end
