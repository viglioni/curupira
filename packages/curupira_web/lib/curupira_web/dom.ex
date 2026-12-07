defmodule CurupiraWeb.DOM do
  @moduledoc """
  DOM manipulation module for CurupiraJS.

  Provides FFI bindings to browser DOM APIs with type-safe Elixir structs.

  ## JavaScript Implementation

  The actual JavaScript implementations are in `js/CurupiraWeb.js`.
  This module only declares the function signatures and types.

  ## Example

      # Query and manipulate DOM
      {:ok, element} = DOM.query_selector("#app")
      updated = DOM.set_inner_text(element, "Hello, World!")
      {:ok, button} = DOM.create_element("button")
      button = DOM.set_attribute(button, "class", "btn-primary")
  """

  use CurupiraJS.FFI

  alias CurupiraWeb.DOM.Element

  # ===========================
  # DOM Query Methods
  # ===========================

  @doc """
  Find an element by CSS selector.

  Returns `{:ok, element}` if found, `{:error, :not_found}` otherwise.

  ## Example

      {:ok, element} = DOM.query_selector("#app")
      {:ok, element} = DOM.query_selector(".container")
      {:error, :not_found} = DOM.query_selector("#nonexistent")
  """
  ffi :query_selector, args: [:string], returns: {:option, :any}
  @spec query_selector(String.t()) :: {:ok, Element.t()} | {:error, :not_found}

  @doc """
  Find all elements matching a CSS selector.

  Returns a list of elements.

  ## Example

      elements = DOM.query_selector_all(".item")
  """
  ffi :query_selector_all, args: [:string], returns: [:any]
  @spec query_selector_all(String.t()) :: [Element.t()]

  @doc """
  Find an element by its ID.

  Returns `{:ok, element}` if found, `{:error, :not_found}` otherwise.

  ## Example

      {:ok, element} = DOM.get_element_by_id("app")
  """
  ffi :get_element_by_id, args: [:string], returns: {:option, :any}
  @spec get_element_by_id(String.t()) :: {:ok, Element.t()} | {:error, :not_found}

  # ===========================
  # DOM Creation Methods
  # ===========================

  @doc """
  Create a new DOM element with the given tag name.

  Returns `{:ok, element}`.

  ## Example

      {:ok, div} = DOM.create_element("div")
      {:ok, button} = DOM.create_element("button")
  """
  ffi :create_element, args: [:string], returns: {:ok, :any}
  @spec create_element(String.t()) :: {:ok, Element.t()}

  # ===========================
  # DOM Manipulation Methods
  # ===========================

  @doc "Set the inner HTML of an element."
  ffi :set_inner_html, args: [:any, :string], returns: :any
  @spec set_inner_html(Element.t(), String.t()) :: Element.t()

  @doc "Set the inner text of an element."
  ffi :set_inner_text, args: [:any, :string], returns: :any
  @spec set_inner_text(Element.t(), String.t()) :: Element.t()

  @doc "Set an attribute on an element."
  ffi :set_attribute, args: [:any, :string, :string], returns: :any
  @spec set_attribute(Element.t(), String.t(), String.t()) :: Element.t()

  @doc "Get an attribute from an element."
  ffi :get_attribute, args: [:any, :string], returns: {:option, :string}
  @spec get_attribute(Element.t(), String.t()) :: {:ok, String.t()} | {:error, :not_found}

  @doc "Add a CSS class to an element."
  ffi :add_class, args: [:any, :string], returns: :any
  @spec add_class(Element.t(), String.t()) :: Element.t()

  @doc "Remove a CSS class from an element."
  ffi :remove_class, args: [:any, :string], returns: :any
  @spec remove_class(Element.t(), String.t()) :: Element.t()

  @doc "Toggle a CSS class on an element."
  ffi :toggle_class, args: [:any, :string], returns: :any
  @spec toggle_class(Element.t(), String.t()) :: Element.t()

  # ===========================
  # DOM Tree Manipulation
  # ===========================

  @doc "Append a child element to a parent element."
  ffi :append_child, args: [:any, :any], returns: :any
  @spec append_child(Element.t(), Element.t()) :: Element.t()

  @doc "Remove an element from its parent."
  ffi :remove, args: [:any], returns: :any
  @spec remove(Element.t()) :: Element.t()

  @doc "Insert an element below (after) a reference element."
  ffi :append_below, args: [:any, :any], returns: :any
  @spec append_below(Element.t(), Element.t()) :: Element.t()

  @doc "Get all children of an element."
  ffi :get_children, args: [:any], returns: [:any]
  @spec get_children(Element.t()) :: [Element.t()]

  @doc "Get all elements with the given tag name."
  ffi :get_elements_by_tag_name, args: [:string], returns: [:any]
  @spec get_elements_by_tag_name(String.t()) :: [Element.t()]

  # ===========================
  # Style Manipulation
  # ===========================

  @doc "Set a CSS style property on an element."
  ffi :set_style, args: [:any, :string, :string], returns: :any
  @spec set_style(Element.t(), String.t(), String.t()) :: Element.t()

  @doc "Set multiple style properties at once."
  ffi :set_styles, args: [:any, :any], returns: :any
  @spec set_styles(Element.t(), map()) :: Element.t()

  # ===========================
  # Dataset (data-* attributes)
  # ===========================

  @doc "Set a data-* attribute on an element."
  ffi :set_dataset, args: [:any, :string, :string], returns: :any
  @spec set_dataset(Element.t(), String.t(), String.t()) :: Element.t()

  @doc "Get a data-* attribute from an element."
  ffi :get_dataset, args: [:any, :string], returns: {:option, :string}
  @spec get_dataset(Element.t(), String.t()) :: {:ok, String.t()} | {:error, :not_found}

  # ===========================
  # Checkbox Helpers
  # ===========================

  @doc "Get a checkbox input by ID."
  ffi :get_checkbox_by_id, args: [:string], returns: {:option, :any}
  @spec get_checkbox_by_id(String.t()) :: {:ok, Element.t()} | {:error, :not_found}

  @doc "Toggle a checkbox's checked state, or set it to a specific value."
  ffi :switch_checkbox, args: [:string, :any], returns: :ok
  @spec switch_checkbox(String.t(), boolean() | nil) :: :ok

  # ===========================
  # Scroll Helpers
  # ===========================

  @doc "Scroll smoothly to an element."
  ffi :scroll_to, args: [:any], returns: :ok
  @spec scroll_to(Element.t()) :: :ok

  # ===========================
  # Advanced innerHTML helpers
  # ===========================

  @doc "Edit innerHTML by applying a transformation function."
  ffi :edit_inner_html_with_fn, args: [:any, :any], returns: :any
  @spec edit_inner_html_with_fn(Element.t(), (String.t() -> String.t())) :: Element.t()

  # ===========================
  # Utility Functions
  # ===========================

  @doc "Check if an element has a CSS class."
  ffi :has_class?, args: [:any, :string], returns: :boolean
  @spec has_class?(Element.t(), String.t()) :: boolean()

  @doc "Get all classes from an element as a list."
  ffi :get_class_list, args: [:any], returns: [:string]
  @spec get_class_list(Element.t()) :: [String.t()]

  @doc "Add multiple CSS classes to an element."
  ffi :add_classes, args: [:any, [:string]], returns: :any
  @spec add_classes(Element.t(), [String.t()]) :: Element.t()

  @doc "Focus an element."
  ffi :focus, args: [:any], returns: :ok
  @spec focus(Element.t()) :: :ok

  @doc "Blur (unfocus) an element."
  ffi :blur, args: [:any], returns: :ok
  @spec blur(Element.t()) :: :ok

  # ===========================
  # Event Handling
  # ===========================

  @doc "Add an event listener to an element."
  ffi :add_event_listener, args: [:any, :string, :any], returns: :any
  @spec add_event_listener(Element.t(), String.t(), function()) :: Element.t()

  @doc "Remove an event listener from an element."
  ffi :remove_event_listener, args: [:any, :string, :any], returns: :any
  @spec remove_event_listener(Element.t(), String.t(), function()) :: Element.t()

  @doc "Add a click event listener to an element."
  ffi :on_click, args: [:any, :any], returns: :any
  @spec on_click(Element.t(), function()) :: Element.t()

  @doc "Add a change event listener to an element."
  ffi :on_change, args: [:any, :any], returns: :any
  @spec on_change(Element.t(), function()) :: Element.t()

  @doc "Add an input event listener to an element."
  ffi :on_input, args: [:any, :any], returns: :any
  @spec on_input(Element.t(), function()) :: Element.t()

  @doc "Add a submit event listener to a form."
  ffi :on_submit, args: [:any, :any], returns: :any
  @spec on_submit(Element.t(), function()) :: Element.t()

  @doc "Add a keydown event listener to an element."
  ffi :on_keydown, args: [:any, :any], returns: :any
  @spec on_keydown(Element.t(), function()) :: Element.t()

  @doc "Add a keyup event listener to an element."
  ffi :on_keyup, args: [:any, :any], returns: :any
  @spec on_keyup(Element.t(), function()) :: Element.t()

  @doc "Add a mouseenter event listener to an element."
  ffi :on_mouseenter, args: [:any, :any], returns: :any
  @spec on_mouseenter(Element.t(), function()) :: Element.t()

  @doc "Add a mouseleave event listener to an element."
  ffi :on_mouseleave, args: [:any, :any], returns: :any
  @spec on_mouseleave(Element.t(), function()) :: Element.t()

  @doc "Add a focus event listener to an element."
  ffi :on_focus, args: [:any, :any], returns: :any
  @spec on_focus(Element.t(), function()) :: Element.t()

  @doc "Add a blur event listener to an element."
  ffi :on_blur, args: [:any, :any], returns: :any
  @spec on_blur(Element.t(), function()) :: Element.t()

  # ===========================
  # Event Utilities
  # ===========================

  @doc "Prevent the default action of an event."
  ffi :prevent_default, args: [:any], returns: :ok

  @doc "Stop event propagation (bubbling)."
  ffi :stop_propagation, args: [:any], returns: :ok

  @doc "Get the value from an event target."
  ffi :get_event_value, args: [:any], returns: {:option, :string}

  @doc "Get the checked state from an event target."
  ffi :get_event_checked, args: [:any], returns: :boolean

  # ===========================
  # Helper Functions
  # ===========================

  @doc """
  Update multiple properties of an element at once.

  Accepts a keyword list of properties to update and applies them in order.
  Returns the updated element.

  ## Example

      element
      |> DOM.update(
        inner_html: "<h1>Hello</h1>",
        on_click: fn event -> IO.puts("Clicked!") end,
        class: "btn-primary",
        style: %{"color" => "red"}
      )

  ## Supported properties

  - `:inner_html` - Set innerHTML
  - `:inner_text` - Set innerText
  - `:text_content` - Alias for inner_text
  - `:value` - Set value (for form inputs)
  - `:class` - Set class attribute
  - `:classes` - Add multiple classes (list)
  - `:style` - Set style (map or string)
  - `:attribute` - Set attribute (tuple: `{name, value}`)
  - `:dataset` - Set data attribute (tuple: `{key, value}`)
  - Event handlers: `:on_click`, `:on_change`, `:on_input`, `:on_submit`,
    `:on_keydown`, `:on_keyup`, `:on_mouseenter`, `:on_mouseleave`,
    `:on_focus`, `:on_blur`
  """
  @spec update(Element.t(), keyword()) :: Element.t()
  def update(element, updates) when is_list(updates) do
    Enum.reduce(updates, element, fn {key, value}, elem ->
      apply_update(elem, key, value)
    end)
  end

  # Content updates
  defp apply_update(elem, :inner_html, value), do: set_inner_html(elem, value)
  defp apply_update(elem, :inner_text, value), do: set_inner_text(elem, value)
  defp apply_update(elem, :text_content, value), do: set_inner_text(elem, value)

  # Attribute updates
  defp apply_update(elem, :class, value), do: set_attribute(elem, "class", value)
  defp apply_update(elem, :id, value), do: set_attribute(elem, "id", value)
  defp apply_update(elem, :value, value), do: set_attribute(elem, "value", value)
  defp apply_update(elem, :attribute, {name, value}), do: set_attribute(elem, name, value)

  # Class manipulation
  defp apply_update(elem, :classes, values) when is_list(values), do: add_classes(elem, values)
  defp apply_update(elem, :add_class, value), do: add_class(elem, value)
  defp apply_update(elem, :remove_class, value), do: remove_class(elem, value)
  defp apply_update(elem, :toggle_class, value), do: toggle_class(elem, value)

  # Style updates
  defp apply_update(elem, :style, value) when is_map(value), do: set_styles(elem, value)
  defp apply_update(elem, :style, {property, value}), do: set_style(elem, property, value)

  # Dataset updates
  defp apply_update(elem, :dataset, {key, value}), do: set_dataset(elem, key, value)

  # Event handlers
  defp apply_update(elem, :on_click, handler), do: on_click(elem, handler)
  defp apply_update(elem, :on_change, handler), do: on_change(elem, handler)
  defp apply_update(elem, :on_input, handler), do: on_input(elem, handler)
  defp apply_update(elem, :on_submit, handler), do: on_submit(elem, handler)
  defp apply_update(elem, :on_keydown, handler), do: on_keydown(elem, handler)
  defp apply_update(elem, :on_keyup, handler), do: on_keyup(elem, handler)
  defp apply_update(elem, :on_mouseenter, handler), do: on_mouseenter(elem, handler)
  defp apply_update(elem, :on_mouseleave, handler), do: on_mouseleave(elem, handler)
  defp apply_update(elem, :on_focus, handler), do: on_focus(elem, handler)
  defp apply_update(elem, :on_blur, handler), do: on_blur(elem, handler)

  # Catch-all for unknown properties
  defp apply_update(elem, key, _value) do
    IO.warn("Unknown property: #{inspect(key)}")
    elem
  end
end
