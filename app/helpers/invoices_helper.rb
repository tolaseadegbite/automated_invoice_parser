module InvoicesHelper
  def status_badge_class(status)
    case status
    when "pending" then "bg-yellow-100 text-yellow-800"
    when "parsing" then "bg-blue-100 text-blue-800"
    when "parsed"  then "bg-green-100 text-green-800"
    when "failed"  then "bg-red-100 text-red-800"
    else "bg-gray-100 text-gray-800"
    end
  end
end
