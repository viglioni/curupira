defmodule CurupiraWeb.DOM.Element do
  @moduledoc """
  Represents a DOM element.

  The `__ref__` field holds the actual JavaScript DOM element reference.
  All other fields are snapshots of the element's properties.
  """

  use TypedStruct

  typedstruct do
    # Core element properties
    field :tag_name, String.t()
    field :id, String.t() | nil
    field :class_name, String.t() | nil

    # Content properties
    field :inner_text, String.t() | nil
    field :inner_html, String.t() | nil
    field :outer_html, String.t() | nil
    field :text_content, String.t() | nil

    # Form element properties
    field :value, String.t() | nil
    field :checked, boolean() | nil
    field :disabled, boolean() | nil
    field :placeholder, String.t() | nil
    field :name, String.t() | nil
    field :type, String.t() | nil

    # Link/Media properties
    field :href, String.t() | nil
    field :src, String.t() | nil
    field :alt, String.t() | nil

    # Attributes and data
    field :attributes, map() | nil
    field :dataset, map() | nil
    field :style, map() | String.t() | nil
    field :class_list, [String.t()] | nil

    # Tree structure
    field :children, [__MODULE__.t()] | nil
    field :parent, __MODULE__.t() | nil

    # JavaScript reference (required)
    field :__ref__, reference()
  end
end
