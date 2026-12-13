.PHONY: test demo grafico clean

test:
	./bin/ara354 --csi -s tests/testes.scm

demo:
	./bin/ara354 demo

grafico:
	./bin/ara354 grafico

clean:
	rm -rf "$${ARA354_CACHE:-$$HOME/.cache/ara354}"
