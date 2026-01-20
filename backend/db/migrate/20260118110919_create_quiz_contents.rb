class CreateQuizContents < ActiveRecord::Migration[8.1]
  def change
    create_table :quiz_contents do |t|
      t.references :user, null: false, foreign_key: true
      t.text :original_text
      t.text :corrected_text
      t.text :context_message
      t.string :category
      t.text :quiz_text
      # postgresql 배열로 저장
      t.string :quiz_answer, array: true, default: []
      t.text :answer_translation
      t.timestamps
    end
  end
end
