class AddExplanationToQuizContents < ActiveRecord::Migration[8.1]
  def change
    add_column :quiz_contents, :explanation, :text
  end
end
