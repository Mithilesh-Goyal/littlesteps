class QuizzesController < ApplicationController
  before_action :require_parent!
  def index
    @quizzes = Quiz.published.order(:min_month)
    @best = current_user.quiz_attempts.group(:quiz_id).maximum(:score)
  end

  def show = @quiz = Quiz.published.find(params[:id])

  def submit
    @quiz = Quiz.published.find(params[:id])
    answers = params[:answers].respond_to?(:to_unsafe_h) ? params[:answers].to_unsafe_h : {}
    @results = @quiz.questions.each_with_index.map do |q, i|
      chosen = answers[i.to_s]
      { question: q, chosen: chosen.present? ? chosen.to_i : nil, correct: chosen.present? && chosen.to_i == q["answer"].to_i }
    end
    @score = @results.count { |r| r[:correct] }
    current_user.quiz_attempts.create!(quiz: @quiz, score: @score, total: @results.size)
    render :result
  end
end
