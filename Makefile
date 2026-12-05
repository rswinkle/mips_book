
DOCS = contents.adoc info.adoc ch0.adoc ch1.adoc ch2.adoc ch3.adoc ch4.adoc ch5.adoc ch6.adoc ch7.adoc refs.adoc

.PHONY: all html pdfbook htmlbook epubbook kdp clean

all: pdfbook htmlbook epubbook

html: ${DOCS}
	asciidoctor ${DOCS}
	mv *.html build/

pdfbook: ${DOCS}
	asciidoctor-pdf -a is_pdf book.adoc -o mips_book.pdf

# KDP paperback interior. Does not replace the A4 web PDF.
# Trim is set in kdp-theme.yml. Rebuild the cover after the page count changes.
kdp: ${DOCS} kdp-theme.yml
	mkdir -p kdp
	asciidoctor-pdf -a is_pdf -a kdp -a media=prepress -a pygments-style=bw -a pdf-theme=kdp-theme.yml book.adoc -o kdp/interior.pdf
	asciidoctor-epub3 book.adoc -o kdp/kindle.epub
	python3 kdp/fix_linenums.py kdp/kindle.epub
	pages=$$(pdfinfo kdp/interior.pdf | awk '/^Pages:/ {print $$2}'); \
	python3 kdp/make_cover.py --pages $$pages \
		--line1 MIPS --line2 "Assembly Programming" --spine "MIPS Assembly Programming" \
		--site mips.robertwinkler.com \
		--paragraph "A hands-on introduction to MIPS assembly for programmers who already know a language like C." \
		--paragraph "You will use the MARS simulator to work through data, system calls, branches, loops, functions and the calling convention, floating point, and the habits that keep assembly readable. Each chapter ends with exercises." \
		--cover kdp/cover.pdf --kindle kdp/kindle-cover.jpg --preview kdp/cover-preview.png

htmlbook:
	asciidoctor book.adoc -o mips_book.html

epubbook:
	asciidoctor-epub3 -a ebook-validate book.adoc -o mips_book.epub

clean:
	rm mips_book.pdf
	rm mips_book.epub
	rm mips_book.html
	rm build/*.html
	rm build/*.pdf

