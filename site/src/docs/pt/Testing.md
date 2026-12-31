[Início](Home)  ›  [Índice](Contents)

# 🧪 Testes antes da implantação

Use um duplicado salvo, mídia copiada e saídas isoladas. Grave macOS, QLab major e build, versão Utilities, revisão de código fonte e método de invocação.

| Ensaio | Provas esperadas |
| --- | --- |
| Compilar de uma fonte limpa | Os arquivos pretendidos aparecem no plano. Sem falhas de dependência ocultas |
| Seleção vazia, única, múltipla e mista | Casos suportados produzem a contagem documentada. Casos inválidos deixam cues não relacionados |
| Cancelar cada diálogo | Sem edições não intencionadas ou reprodução |
| Mudar o foco com dois projetos abertos | Operação fica com o workspace capturado ou pára em segurança |
| Editar e Show Mode | Os resultados correspondem à política predefinida |
| Corre duas vezes. | Repetições, comutações ou faltas conforme documentado |
| Salvar, reabrir e inspecionar | Alvos, Notas, patches e gatilhos permanecem válidos |
| Atualizar um Recall personalizado | Proteger e Ignorar comporte-se como documentado. Verifique a fonte anterior na cópia de segurança |

Para cada grande, grave **passed**, **failed** ou **not tested** suportado separadamente. Uma compilação bem- sucedida sozinho é insuficiente para uma etiqueta estável.

[Build checks](Building) · [Report results](Contributing)
