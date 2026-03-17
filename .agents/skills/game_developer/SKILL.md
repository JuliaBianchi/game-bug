---
name: "Desenvolvedor de Jogos"
description: "Lógica geral de jogos, física, matemática para games e padrões fundamentais."
---

# Game Developer Skill

Esta skill deve ser consultada para resolver problemas fundamentais de desenvolvimento de jogos.

## Princípios
1. **Loop de Jogo**: Sempre considere o `update(dt)` como o coração da lógica, mantendo cálculos independentes da taxa de quadros usando `dt`.
2. **Matemática Vetorial**: Utilize vetores para movimento, aceleração e fricção.
3. **Estados de Jogo**: Mantenha uma separação clara entre estados (Menu, Playing, GameOver, Paused).
4. **Otimização**: Evite alocações pesadas dentro do loop de renderização ou update.
