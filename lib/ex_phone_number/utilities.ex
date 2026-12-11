defmodule ExPhoneNumber.Utilities do
  @moduledoc false

  alias ExPhoneNumber.Constants.Values
  alias ExPhoneNumber.Metadata.PhoneNumberDescription

  def is_nil_or_empty?(nil), do: true
  def is_nil_or_empty?(string) when is_binary(string), do: String.length(string) == 0
  def is_nil_or_empty?(_), do: false

  def is_number_matching_description?(number, %PhoneNumberDescription{} = description)
      when is_binary(number) do
    if description.possible_lengths == Values.description_default_length() or
         description.national_number_pattern == Values.description_default_pattern() do
      false
    else
      matches_entirely?(description.national_number_pattern, number)
    end
  end

  def matches_entirely?(nil, _string), do: false

  # Keep the options of a compiled pattern (e.g. "iu" on the phone number patterns) when anchoring
  # it: without them the pattern is case-sensitive and matches bytes instead of characters.
  def matches_entirely?(%Regex{} = regex, string),
    do: anchored_match?(Regex.compile!("^(?:" <> Regex.source(regex) <> ")$", Regex.opts(regex)), string)

  def matches_entirely?(regex, string), do: anchored_match?(~r/^(?:#{regex})$/, string)

  defp anchored_match?(regex, string) do
    case Regex.run(regex, string, return: :index) do
      [{_index, length} | _tail] -> Kernel.byte_size(string) == length
      _ -> false
    end
  end
end
