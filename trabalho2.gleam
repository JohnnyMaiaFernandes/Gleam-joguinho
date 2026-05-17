//TRABALHO 2
//Integrantes:
//Johnny Maia Fernandes RA: 140363
//Gustavo Valério dos Santos RA: 139067

import sgleam/check
import gleam/int 
import gleam/list

/// Representação da prova de um candidato
pub type Prova { 
    Prova(candidato: Int, redacao: Float, respostas: List(Int))
}

/// Representação da nota de um candidato 
pub type Nota { 
    Nota(candidato: Int, nota: Float)
}

/// Representa o valor da maior alternativa possivel numa questão somatória
/// Exemplo: 16, ou seja [1, 2, 4, 8, 16]
/// Exemplo: 32, ou seja [1, 2, 4, 8, 16, 32]
const maior_alternativa = 16


/// Recebe uma lista de *provas* e uma lista com o *gabarito*, e devolve
/// uma lista com o desempenho(candidato e sua nota) em ordem não crescente 
pub fn geral(provas: List(Prova), gabarito: List(Int)) -> List(Nota) { 
  ordena(calcula_todas_provas(list.filter(provas, fn(r: Prova) {r.redacao != 0.0}), gabarito))
}

/// Testes da função *geral*
pub fn geral_examples(){
  let provas = [
      Prova(3211, 80.0, [4, 10, 4, 16, 10]),
      Prova(7102, 0.0,   [1, 2, 3, 4, 5]),
      Prova(1234, 90.0, [21, 8, 8, 8, 14]),
      Prova(5812, 32.0, [20, 0, 8, 16, 1]),
      Prova(9123, 0.0,   [5, 4, 3, 2, 1]),
  ]
  let gabarito = [21, 10, 8, 16, 15]
  check.eq(geral(provas, gabarito), [Nota(1234, 109.5), Nota(3211, 97.0), Nota(5812, 49.5)])
}



/// Ordena uma lista de Notas em ordem não crescente
pub fn ordena(lst: List(Nota)) -> List(Nota) {
  list.fold_right(lst, [], fn(x, acc) {insere_ordenado(x, acc)})
}

/// Testes da função *ordena*
pub fn ordena_examples() {
  check.eq(ordena([]), [])
  check.eq(ordena([Nota(1, 10.0)]), [Nota(1, 10.0)])
  check.eq(ordena([Nota(1, 10.0), Nota(2, 20.0), Nota(3, 15.0)]), [Nota(2, 20.0), Nota(3, 15.0), Nota(1, 10.0)])
  check.eq(ordena([Nota(1, 30.0), Nota(2, 20.0), Nota(3, 25.0), Nota(4, 40.0)]), [Nota(4, 40.0), Nota(1, 30.0), Nota(3, 25.0), Nota(2, 20.0)])
}



/// Insere uma Nota em uma lista de Notas já ordenada em ordem não crescente
pub fn insere_ordenado(x: Nota, lst: List(Nota)) -> List(Nota) {
  case lst {
    [] -> [x]
    [y, ..resto] if x.nota >=. y.nota -> [x, y, ..resto]
    [y, ..resto] -> [y, ..insere_ordenado(resto, x)]
  }
}

/// Testes da função *insere_ordenado*
pub fn insere_ordenado_examples() {
  check.eq(insere_ordenado([], Nota(1, 10.0)), [Nota(1, 10.0)])
  check.eq(insere_ordenado([Nota(2, 20.0)], Nota(1, 10.0)), [Nota(2, 20.0), Nota(1, 10.0)])
  check.eq(insere_ordenado([Nota(2, 20.0)], Nota(3, 30.0)), [Nota(3, 30.0), Nota(2, 20.0)])
  check.eq(insere_ordenado([Nota(2, 20.0), Nota(1, 10.0)], Nota(3, 15.0)), [Nota(2, 20.0), Nota(3, 15.0), Nota(1, 10.0)])
}



/// Calcula as notas de todas as provas, a partir de uma lista de provas e de um gabarito
pub fn calcula_todas_provas(provas: List(Prova), gabarito: List(Int)) -> List(Nota) { 
  case provas { 
    [] -> []
    [p, ..resto] -> [Nota(p.candidato, calcula_prova(p.respostas, gabarito) +. p.redacao), ..calcula_todas_provas(resto, gabarito)]
  }
}

/// Testes da função *calcula_todas_provas*
pub fn calcula_todas_provas_examples(){ 
    let provas = [Prova(1, 120.0, [16, 8, 4, 2, 1]), Prova(3, 113.0, [0, 0, 0, 0, 4])]
    let gabarito = [16, 4, 0, 2, 4]
    check.eq(calcula_todas_provas(provas, gabarito), [Nota(1, 132.0), Nota(3, 125.0)])    
} 



/// Calcula a nota de uma prova, a partir das respostas do gabarito
pub fn calcula_prova(respostas: List(Int), gabarito: List(Int)) -> Float { 
    case respostas, gabarito { 
        [r, ..r_resto], [g, ..g_resto] if r == g -> 6.0 +. calcula_prova(r_resto, g_resto) //Questão Gabaritada!!!
        [r, ..r_resto], [g, ..g_resto] -> {
        let rsp = alternativas(r, maior_alternativa)
        let gbt = alternativas(g, maior_alternativa)
        case resposta_zerada(rsp, gbt) {
            True -> 0.0 //Questão zerada!!!
            False -> 6.0 /. int.to_float(list.length(gbt)) *. int.to_float(list.length(rsp))  //Questão parcialmente acertada!!!
        } +. calcula_prova(r_resto, g_resto)
        }
        _, _ -> 0.0
    }
}

/// Teste da função *calcula_prova*
pub fn calcula_prova_examples(){ 
    check.eq(calcula_prova([0], [0]), 6.0)
    check.eq(calcula_prova([], []), 0.0)
    check.eq(calcula_prova([16, 8, 4, 2, 1], [16, 8, 4, 2, 1]), 30.0)
    check.eq(calcula_prova([21, 31, 31, 2, 1], [0, 0, 0, 0, 0]), 0.0)
    check.eq(calcula_prova([20, 2, 4, 5, 1], [21, 4, 6, 6, 31]), 8.2)
    check.eq(calcula_prova([20, 8, 4, 5, 1], [21, 8, 6, 2, 31]), 14.2) 
    check.eq(calcula_prova([1, 3, 7, 15, 31], [31, 31, 31, 31, 31]), 18.0)
}



/// Verifica se a resposta do candidato será zerada numa questão
pub fn resposta_zerada(resposta: List(Int), gabarito: List(Int)) -> Bool {
  case resposta { 
    [] -> False 
    [r, ..resto] -> !list.contains(gabarito, r) || resposta_zerada(resto, gabarito)
  }
}

/// Teste da função *resposta_zerada*
pub fn resposta_zerada_examples(){ 
    check.eq(resposta_zerada([1], [1]), False)
    check.eq(resposta_zerada([], []), False)
    check.eq(resposta_zerada([16, 8, 4, 2, 1], [16, 8, 2, 1]), True)
    check.eq(resposta_zerada([16], []), True) 
    check.eq(resposta_zerada([4], [4, 2]), False) 
}



/// Processa *n* e transforma numa lista podendo conter os seguintes números: {1, 2, 4, 8, 16}, 
/// sendo que a soma desta lista resulte em *n*, sendo que *alternativa* é a maior alternativa possivel
/// tendo como 16 como a maior no programa.
/// Exemplos: 
/// 21 -> (16 + 4 + 1)         -> [16, 4, 1]
/// 31 -> (16 + 8 + 4 + 2 + 1) -> [16, 8, 4, 2, 1]
/// 0  -> ()                   -> []
pub fn alternativas(n: Int, alternativa: Int) -> List(Int) {
  case n == 0 || alternativa < 1 {
    True -> []
    False -> {
      case n - alternativa >= 0 {
        True -> [alternativa, ..alternativas(n - alternativa, alternativa / 2)]
        False -> alternativas(n, alternativa / 2)
      }
    }
  }
}

/// Teste da função *alternativas*
pub fn alternativas_examples() {
  check.eq(alternativas(0, 16), [])
  check.eq(alternativas(1, 16), [1])
  check.eq(alternativas(3, 16), [2, 1])
  check.eq(alternativas(5, 16), [4, 1])
  check.eq(alternativas(10, 16), [8, 2])
  check.eq(alternativas(15, 16), [8, 4, 2, 1])
  check.eq(alternativas(16, 16), [16])
  check.eq(alternativas(31, 16), [16, 8, 4, 2, 1])
}