// 同一名卖家、同一参考价。每次重新从初始储备算，不对真实资产估值。
const labels = {
  zh: [
    '卖出数量',
    '单价 100 的买单数量',
    '最低到手量',
    '未成交',
    '报价不足，未兑换',
    '订单簿零手续费。资金池初始有 1,000 DEMO 和 100,000 POINT，费率 0.3%，结果向下取整。每次调整都从头计算。',
  ],
  zhHant: [
    '賣出數量',
    '單價 100 的買單數量',
    '最低可得數量',
    '未成交',
    '報價不足，未兌換',
    '訂單簿零手續費。資金池初始有 1,000 DEMO 和 100,000 POINT，費率 0.3%，結果無條件捨去小數。每次調整都重新計算。',
  ],
  en: [
    'Amount to sell',
    'Buy volume at 100',
    'Minimum output',
    'Unfilled',
    'Quote below minimum, no swap',
    'No order book fee. The pool starts with 1,000 DEMO and 100,000 POINT, charges 0.3% and rounds down. Each change starts a fresh calculation.',
  ],
  bo: [
    'འཚོང་ཚད།',
    'རིན་ 100 ལ་ཉོ་ཚད།',
    'ཐོབ་འབོར་ཉུང་ཤོས།',
    'བཙོང་མེད།',
    'རིན་གོང་དམའ་བས་བརྗེ་མེད།',
    'མངགས་ཐོའི་གླ་མེད། མ་རྩ་ 1,000 DEMO དང་ 100,000 POINT ལས་གླ་ 0.3% ཕུད་ནས་འོག་ཕྱོགས་སུ་སྒྲིལ། ཐེངས་རེར་བསྐྱར་རྩིས་བྱེད།',
  ],
  ja: [
    '売却量',
    '単価 100 での買い注文量',
    '最低受取量',
    '未約定',
    '見積額が下限未満のため交換なし',
    '注文板の手数料はゼロ。プールは 1,000 DEMO と 100,000 POINT から始まり、手数料は 0.3%。端数を切り捨て、毎回初期値から再計算します。',
  ],
  fr: [
    'Quantité à vendre',
    'Volume acheteur à 100',
    'Minimum à recevoir',
    'Non exécuté',
    'Devis insuffisant, aucun échange',
    'Carnet sans frais. Le pool contient au départ 1 000 DEMO et 100 000 POINT. Frais de 0,3 %, arrondi inférieur. Chaque modification relance le calcul initial.',
  ],
  es: [
    'Cantidad a vender',
    'Demanda a 100',
    'Mínimo a recibir',
    'Sin ejecutar',
    'Cotización inferior al mínimo, sin intercambio',
    'Libro sin comisiones. Fondo inicial de 1.000 DEMO y 100.000 POINT. Comisión del 0,3 % y redondeo hacia abajo. Cada cambio reinicia el cálculo.',
  ],
  de: [
    'Verkaufsmenge',
    'Kaufmenge zum Preis 100',
    'Mindestausgabe',
    'Offen',
    'Angebot zu niedrig, kein Tausch',
    'Orderbuch ohne Gebühren. Anfangsbestand 1.000 DEMO und 100.000 POINT. Poolgebühr 0,3 %, abgerundet. Jede Änderung startet eine neue Berechnung.',
  ],
  ru: [
    'Объём продажи',
    'Спрос по цене 100',
    'Минимум к получению',
    'Не исполнено',
    'Ниже минимума, обмен отменён',
    'В книге заявок нет комиссии. В пуле 1 000 DEMO и 100 000 POINT. Комиссия 0,3 %, округление вниз. Каждый расчёт начинается с исходных значений.',
  ],
  ko: [
    '매도 수량',
    '단가 100 매수 수량',
    '최소 수령량',
    '미체결',
    '최소 수령량 미달로 교환되지 않음',
    '호가창 수수료는 없습니다. 풀의 초기 잔고는 1,000 DEMO와 100,000 POINT입니다. 수수료는 0.3%이고 소수점 이하는 버립니다. 바꿀 때마다 처음부터 계산합니다.',
  ],
}
const values = [2, 2, 199]
export function compare(panel, lang, t) {
  const titles = labels[lang]
  const fields = values
    .map(
      (v, i) =>
        '<label class="slider"><span>' +
        ['', 'CEX · ', 'DEX · '][i] +
        titles[i] +
        '</span>' +
        '<input type="range" min="' +
        (i === 0 ? 1 : 0) +
        '" max="' +
        (i === 2 ? 500 : 5) +
        '" value="' +
        v +
        '"><output></output></label>',
    )
    .join('')
  panel.innerHTML =
    '<div class="form">' +
    fields +
    '</div><div id="answer" role="status"></div><p class="explain">' +
    titles[5] +
    '</p><a class="more" href="#equal-input">' +
    t.chapter +
    ' →</a>'
  const render = () => {
    const [qty, bids, min] = values,
      filled = Math.min(qty, bids)
    const quote = Math.floor((100000 * qty * 997) / (1000 * 1000 + qty * 997))
    panel.querySelectorAll('output').forEach((o, i) => {
      o.textContent = values[i] + (i === 2 ? ' POINT' : ' DEMO')
    })
    panel.querySelector('#answer').innerHTML =
      '<strong>CEX</strong> · ' +
      filled * 100 +
      ' POINT · ' +
      titles[3] +
      ' ' +
      (qty - filled) +
      ' DEMO<br><strong>DEX</strong> · ' +
      quote +
      ' POINT ' +
      (quote < min ? '&lt; ' + min + ' · ' + titles[4] : '≥ ' + min + ' ✓')
  }
  panel.querySelectorAll('input').forEach(
    (el, i) =>
      (el.oninput = () => {
        values[i] = Number(el.value)
        render()
      }),
  )
  render()
}
