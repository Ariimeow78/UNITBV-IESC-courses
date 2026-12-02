##
# Display Port: Electromagnetic Emissions and High-Speed Signal Transmission
#
# @file
# @version 0.1

TARGET = paper
ORG    = $(TARGET).org
CFG    = config.org
TEX    = $(TARGET).tex
PDF    = $(TARGET).pdf
BIB    = biblio.bib

EMACS_EVAL = "(progn \
  (require 'ox-latex) \
  (add-to-list 'org-latex-classes \
    '(\"IEEEtran\" \"\\\\documentclass[conference]{IEEEtran}\" \
      (\"\\\\section{%s}\" . \"\\\\section*{%s}\") \
      (\"\\\\subsection{%s}\" . \"\\\\subsection*{%s}\") \
      (\"\\\\subsubsection{%s}\" . \"\\\\subsubsection*{%s}\") \
      (\"\\\\paragraph{%s}\" . \"\\\\paragraph*{%s}\"))) \
  (find-file \"$(ORG)\") \
  (org-latex-export-to-latex))"

.PHONY: all clean

all: $(PDF)

$(TEX): $(ORG) $(CFG)
	emacs --batch --eval $(EMACS_EVAL)

$(PDF): $(TEX) $(BIB)
	pdflatex -interaction=nonstopmode $(TEX)
	bibtex $(TARGET)
	pdflatex -interaction=nonstopmode $(TEX)
	pdflatex -interaction=nonstopmode $(TEX)

clean:
	rm -f $(TEX) $(PDF) *.aux *.bbl *.blg *.log *.out

# end
