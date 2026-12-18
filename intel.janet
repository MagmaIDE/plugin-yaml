# Pure-Janet JetBrains-style language intelligence for yaml.

(def- yaml-keywords ["true" "false" "null" "yes" "no"])
(def- yaml-stdlib ["version:" "name:" "services:" "jobs:" "steps:"])
(def- yaml-symbol-rules [["- name: " "module"]])
(def- yaml-import-prefixes [])

(def- yaml-dup-key-inspection
  {:id "yaml.duplicate-key"
   :severity "warning"
   :check (fn [buf _ _]
            (def lines (string/split "\n" (buffer/slice buf 0 (buffer/len buf))))
            (def seen @{})
            (def out @[])
            (var section "")
            (for i 0 (length lines)
              (def trimmed (string/trim (in lines i)))
              (cond
                (string/has-prefix? "[" trimmed) (set section trimmed)
                (or (empty? trimmed) (string/has-prefix? "#" trimmed) (string/has-prefix? ";" trimmed)) nil
                (when-let [sep (or (string/find "=" trimmed) (string/find ":" trimmed))]
                  (def k (string section "::" (string/trim (string/slice trimmed 0 sep))))
                  (if (get seen k)
                    (array/push out [(+ i 1) 0 (+ i 1) sep (string "Duplicate key: " (string/trim (string/slice trimmed 0 sep)))])
                    (put seen k true)))))
            out)})
(lang-intel/define "yaml"
  {:keywords yaml-keywords
    :completions (janet-intel/context-completions "yaml" yaml-stdlib)
    :formatter (fn [text &] (janet-format/clean text {:indent 2}))
    :analyze (fn [buf path text]
               (janet-intel/analyze-text "yaml" buf path text yaml-symbol-rules yaml-import-prefixes))
    :hover (janet-intel/hover-with-ast "yaml")
    :inspections [(janet-intel/todo-inspection "yaml")
                  (janet-intel/trailing-ws-inspection "yaml") yaml-dup-key-inspection]
    :intentions [(janet-intel/flip-eq-intention "yaml")
                 (janet-intel/doc-comment-intention "yaml" "#")]})
