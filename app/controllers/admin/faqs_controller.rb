class Admin::FaqsController < Admin::ResourceController
  self.resource_class = Faq
  self.title = "FAQs"
  self.order_by = { position: :asc, id: :asc }
  self.permitted = %i[question_en question_hi answer_en answer_hi position published]
  self.columns = [ [ "Question", ->(r) { r.question_en } ], [ "Order", ->(r) { r.position } ], [ "Status", ->(r) { r.published? ? "Published" : "Hidden" } ] ]
  self.fields = [
    { name: :question_en, label: "Question (English)" }, { name: :question_hi, label: "Question (Hindi)" },
    { name: :answer_en, label: "Answer (English)", as: :text, rows: 5 }, { name: :answer_hi, label: "Answer (Hindi)", as: :text, rows: 5 },
    { name: :position, label: "Order", as: :number }, { name: :published, label: "Published", as: :check }
  ]
  def defaults = { published: true }
end
