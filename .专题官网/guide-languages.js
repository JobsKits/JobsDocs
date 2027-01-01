// actions 与 guide-lab.js 的功能顺序一致。每个专题依次给出标题、导语和示例标签。
// 简体文案与 macOS 的三项技术名称取自 guides.mjs，正文和代码不参与翻译。
const copy = {
  zh: {
    compare: '三种写法对照',
    lab: '示例速查',
    actions: ['新建窗口', '保序去重', '实时预览', '窗口菜单', '共享偏好', '导入文本', '另存结果'],
  },
  zhHant: {
    compare: '三種寫法對照',
    lab: '範例速查',
    actions: ['新增視窗', '依原順序去重', '即時預覽', '視窗選單', '共用偏好設定', '匯入文字', '另存結果'],
    mac: [
      'macOS 原生開發',
      '用一款移除重複行的工具，練習管理多個視窗、選單和檔案權限。對照三種寫法，找出每個動作由誰處理、狀態存在哪裡。',
    ],
    oc: [
      'Objective-C 開發筆記',
      '從一塊記憶體、一個物件和一次回呼開始，追蹤指標、所有權與生命週期，再回到專案中排查問題。',
      ['指標', '複製', '回呼'],
    ],
    swift: [
      'Swift 語言與實作',
      '從值語意、閉包讀到並行隔離。先預測程式碼的執行結果，再查語法、專案實例和面試追問。',
      ['值語意', '集合', '並行'],
    ],
    ui: [
      'SwiftUI 介面開發',
      '用狀態驅動熟悉的 UIKit 互動。從編輯、取消與儲存，判斷誰持有資料、誰負責顯示。',
      ['本機狀態', '共用編輯', '版面配置'],
    ],
    py: [
      'Python 開發手冊',
      '把 iOS 專案的日常工作寫成可重複執行的腳本。從物件與容器開始，再處理檔案、相依套件、並行與測試。',
      ['複製', '移除重複項', '路徑'],
    ],
    seo: [
      'SEO 學習筆記',
      '從網頁原始碼查看標題、連結與內容。複習術語、工具與搜尋流程，平台規則請查閱最新官方說明。',
      ['網頁標題', '連結', '替代文字'],
    ],
    rn: [
      'React Native 實戰',
      '用 TypeScript 製作出門清單，處理輸入、勾選和篩選。運用 iOS 的列表經驗，實際比較兩個平台的表現。',
      ['資料', '更新', '篩選'],
    ],
  },
  bo: {
    compare: 'འབྲི་ཐབས་གསུམ་བསྡུར་བ།',
    lab: 'དཔེ་མཚོན།',
    actions: [
      'སྒེའུ་ཁུང་གསར་པ།',
      'གོ་རིམ་མ་བསྒྱུར་བར་བསྐྱར་ཟློས་སེལ་བ།',
      'འཕྲལ་མར་སྔོན་ལྟ།',
      'སྒེའུ་ཁུང་གི་འདེམས་ཐོ།',
      'ཐུན་མོང་གི་སྒྲིག་འགོད།',
      'ཡི་གེ་ནང་འདྲེན།',
      'འབྲས་བུ་ལོགས་སུ་ཉར་བ།',
    ],
    mac: [
      'macOS མ་ལག་གི་མཉེན་ཆས་གསར་སྤེལ།',
      'ཡིག་ཕྲེང་བསྐྱར་ཟློས་སེལ་བའི་ལག་ཆ་ཞིག་བཟོས་ནས་སྒེའུ་ཁུང་དང་། འདེམས་ཐོ། ཡིག་ཆའི་སྤྱོད་དབང་བཅས་དོ་དམ་བྱ་ཐབས་གསུམ་བསྡུར་རོགས།',
    ],
    oc: [
      'Objective-C གསར་སྤེལ་ཟིན་བྲིས།',
      'དཔེ་མཚོན་ལས་དངོས་པོ་ཞིག་སུས་ཉར་བ་དང་ག་དུས་གློད་པར་ལྟོས། དེ་ནས་ནང་གསོག་གི་དཀའ་ངལ་འཚོལ།',
      ['སྟོན་མདའ།', 'འདྲ་བཤུས།', 'ཕྱིར་འབོད།'],
    ],
    swift: [
      'Swift སྐད་བརྡ་དང་ལག་ལེན།',
      'ཐོག་མར་ཨང་རྟགས་ཀྱི་འབྲས་བུ་ཚོད་དཔག་བྱོས། དེ་ནས་རིན་ཐང་འདྲ་བཤུས་དང་ closure དང་ actor ཡི་དཔེ་ལ་ལྟོས།',
      ['རིན་ཐང་།', 'ཚོགས།', 'མཉམ་སྒྲུབ།'],
    ],
    ui: [
      'SwiftUI འཆར་ངོས་བཟོ་ཐབས།',
      'རྩོམ་སྒྲིག་དང་། ཕྱིར་འཐེན། ཉར་ཚགས་བཅས་བྱེད་སྐབས་གཞི་གྲངས་གང་དུ་ཉར་བ་དང་གང་དུ་མངོན་པར་ལྟོས།',
      ['རང་གནས།', 'མཉམ་སྒྲིག', 'བཀོད་པ།'],
    ],
    py: [
      'Python གསར་སྤེལ་ལག་དེབ།',
      'Python སྤྱད་ནས་ iOS ལས་གཞིའི་རྒྱུན་ལྡན་གྱི་ལས་ཀ་རང་འགུལ་དུ་སྒྲུབས། རེའུ་མིག་དང་ཡིག་ཆ་ནས་འགོ་བརྩམས་ཏེ་ཚོད་ལྟ་བྱོས།',
      ['འདྲ་བཤུས།', 'བསྐྱར་ཟློས་སེལ་བ།', 'ལམ་བུ།'],
    ],
    seo: [
      'SEO སློབ་སྦྱོང་ཟིན་བྲིས།',
      'HTML ནང་དུ་དྲ་ངོས་ཀྱི་ཁ་བྱང་དང་སྦྲེལ་ཐག་ལ་ལྟོས། དྲ་ཚིགས་སོ་སོའི་སྒྲིག་སྲོལ་གསར་ཤོས་གཞུང་ཕྱོགས་ཀྱི་ཡིག་ཆ་ལས་འཚོལ།',
      ['ཁ་བྱང་།', 'སྦྲེལ་ཐག', 'ཚབ་ཡིག'],
    ],
    rn: [
      'React Native ལག་ལེན།',
      'TypeScript སྤྱད་ནས་ཕྱིར་འགྲོ་སྐབས་ཁྱེར་དགོས་པའི་དངོས་པོའི་ཐོ་ཞིག་བཟོས། རྣམ་གྲངས་སྣོན་པ་དང་འདེམས་པ་མ་ལག་གཉིས་ཀར་ཚོད་ལྟ་བྱོས།',
      ['གཞི་གྲངས།', 'གསར་སྒྱུར།', 'ཚགས་རྒྱག་པ།'],
    ],
  },
  en: {
    compare: 'Compare three implementations',
    lab: 'Examples at a glance',
    actions: [
      'New window',
      'Remove duplicates in order',
      'Live preview',
      'Active window commands',
      'Shared settings',
      'Import text',
      'Save results as…',
    ],
    mac: [
      'Native macOS development',
      'Build a tool that removes duplicate lines. Compare how three versions handle windows, menu commands and file access, and see where each keeps its state.',
    ],
    oc: [
      'Objective-C development notes',
      'Trace a pointer, an object and a callback to see who owns the object and when it gets released. Apply that to memory bugs in your project.',
      ['Pointers', 'Copying', 'Callbacks'],
    ],
    swift: [
      'Swift in practice',
      'Predict what each snippet will do, then explore value semantics, closures and actor isolation through project examples and interview questions.',
      ['Value semantics', 'Collections', 'Concurrency'],
    ],
    ui: [
      'Building interfaces with SwiftUI',
      'Rebuild a familiar UIKit interaction with state. Follow an edit through cancellation or saving to see which view owns the data and which displays it.',
      ['Local state', 'Shared editing', 'Layout'],
    ],
    py: [
      'Python developer handbook',
      'Turn routine iOS tasks into reusable scripts. Start with objects and containers, then work with files, dependencies, concurrency and tests.',
      ['Copying', 'Deduplication', 'Paths'],
    ],
    seo: [
      'SEO study notes',
      'Inspect titles, links and content in the HTML. Use these notes to review search concepts and tools, and check current rules in each platform’s documentation.',
      ['Page titles', 'Links', 'Alt text'],
    ],
    rn: [
      'React Native in practice',
      'Build a packing checklist with TypeScript. Add, check off and filter items, then compare how the list behaves on iOS and Android.',
      ['Data', 'Updates', 'Filtering'],
    ],
  },
  ja: {
    compare: '3 つの実装を比較',
    lab: 'コード例の早見表',
    actions: [
      '新規ウインドウ',
      '順序を保って重複を削除',
      'ライブプレビュー',
      'ウインドウのメニュー操作',
      '共通設定',
      'テキストの読み込み',
      '結果を別名で保存',
    ],
    mac: [
      'macOS ネイティブアプリ開発',
      '重複行を削除するツールで、複数のウインドウやメニュー、ファイルのアクセス権を扱います。3 つの実装で操作の受け取り方と状態の保存先を比べます。',
    ],
    oc: [
      'Objective-C 開発ノート',
      'ポインタ、オブジェクト、コールバックの例をたどり、誰がオブジェクトを保持し、いつ解放されるかを調べます。',
      ['ポインタ', 'コピー', 'コールバック'],
    ],
    swift: [
      '実践 Swift',
      '短いコードの実行結果を予想してみましょう。実例と面接問題を通して、値の扱い、クロージャ、アクターによる分離を学びます。',
      ['値のコピー', 'コレクション', '並行処理'],
    ],
    ui: [
      'SwiftUI で画面を作る',
      'UIKit でおなじみの操作を、状態に応じて動く画面で再現します。編集、キャンセル、保存を通して、データの保持と表示の役割を確かめます。',
      ['ローカル状態', '値の共有と編集', 'レイアウト'],
    ],
    py: [
      'Python 開発ハンドブック',
      'iOS 開発の日常作業をスクリプトで自動化します。オブジェクトとコンテナから始め、ファイル、依存関係、並行処理、テストを扱います。',
      ['コピー', '重複の削除', 'パス'],
    ],
    seo: [
      'SEO 学習ノート',
      'HTML でタイトル、リンク、本文を確認し、検索の仕組みやツールを復習します。各サービスの最新ルールは公式資料で確認してください。',
      ['ページタイトル', 'リンク', '代替テキスト'],
    ],
    rn: [
      '実践 React Native',
      'TypeScript で持ち物リストを作ります。項目の入力、チェック、絞り込みを実装し、iOS と Android で動作を比べます。',
      ['データ', '更新', '絞り込み'],
    ],
  },
  fr: {
    compare: 'Comparer trois versions',
    lab: 'Exemples en bref',
    actions: [
      'Nouvelle fenêtre',
      'Dédoublonner sans trier',
      'Aperçu en direct',
      'Commandes de la fenêtre active',
      'Réglages partagés',
      'Importer du texte',
      'Enregistrer le résultat sous…',
    ],
    mac: [
      'Développement natif sur macOS',
      'Créez un outil qui supprime les lignes en double. Comparez la gestion des fenêtres, des menus et des droits d’accès aux fichiers dans trois versions.',
    ],
    oc: [
      'Notes sur Objective-C',
      'Suivez un pointeur, un objet et une fonction de rappel pour comprendre qui conserve l’objet et quand il est libéré.',
      ['Pointeurs', 'Copie', 'Fonctions de rappel'],
    ],
    swift: [
      'Swift en pratique',
      'Anticipez le résultat de chaque extrait, puis étudiez les types valeur, les closures et l’isolation des acteurs à partir de cas pratiques et de questions d’entretien.',
      ['Types valeur', 'Collections', 'Concurrence'],
    ],
    ui: [
      'Créer des interfaces avec SwiftUI',
      'Reprenez une interaction UIKit. Modifiez une valeur, annulez ou enregistrez pour voir quelle vue détient les données et laquelle les affiche.',
      ['État local', 'Édition partagée', 'Mise en page'],
    ],
    py: [
      'Guide de développement Python',
      'Automatisez vos tâches courantes sur iOS. Des objets et conteneurs, passez aux fichiers, aux dépendances, à la concurrence et aux tests.',
      ['Copie', 'Dédoublonnage', 'Chemins'],
    ],
    seo: [
      'Notes sur le SEO',
      'Examinez les titres, les liens et le contenu HTML. Revoyez les outils et le fonctionnement de la recherche. Vérifiez les règles en vigueur dans la documentation officielle.',
      ['Titre de page', 'Liens', 'Texte alternatif'],
    ],
    rn: [
      'React Native en pratique',
      'Créez une liste de voyage en TypeScript. Ajoutez, cochez et filtrez les éléments, puis comparez le résultat sur iOS et Android.',
      ['Données', 'Mise à jour', 'Filtrage'],
    ],
  },
  es: {
    compare: 'Comparar tres versiones',
    lab: 'Ejemplos rápidos',
    actions: [
      'Nueva ventana',
      'Quitar duplicados sin reordenar',
      'Vista previa en vivo',
      'Comandos de la ventana activa',
      'Ajustes compartidos',
      'Importar texto',
      'Guardar resultado como…',
    ],
    mac: [
      'Desarrollo nativo para macOS',
      'Crea una herramienta que elimine líneas duplicadas. Compara cómo gestionan tres versiones las ventanas, los menús, los permisos de archivo y el estado.',
    ],
    oc: [
      'Apuntes de Objective-C',
      'Sigue un puntero, un objeto y una función de retorno para descubrir quién conserva el objeto y cuándo se libera.',
      ['Punteros', 'Copia', 'Callbacks'],
    ],
    swift: [
      'Swift en la práctica',
      'Predice el resultado de cada fragmento. Estudia los tipos de valor, los cierres y el aislamiento de los actores con casos prácticos y preguntas de entrevista.',
      ['Tipos de valor', 'Colecciones', 'Concurrencia'],
    ],
    ui: [
      'Interfaces con SwiftUI',
      'Recrea una interacción de UIKit a partir del estado. Edita, cancela o guarda para ver qué vista mantiene los datos y cuál los muestra.',
      ['Estado local', 'Edición compartida', 'Diseño'],
    ],
    py: [
      'Manual de desarrollo en Python',
      'Automatiza las tareas habituales de tus proyectos de iOS. Empieza con objetos y contenedores y sigue con archivos, dependencias, concurrencia y pruebas.',
      ['Copia', 'Quitar duplicados', 'Rutas'],
    ],
    seo: [
      'Apuntes de SEO',
      'Revisa títulos, enlaces y contenido en el HTML. Repasa cómo funcionan los buscadores y consulta las normas vigentes en la documentación de cada plataforma.',
      ['Título de página', 'Enlaces', 'Texto alternativo'],
    ],
    rn: [
      'React Native en la práctica',
      'Crea una lista de equipaje en TypeScript. Añade, marca y filtra elementos y compara el resultado en iOS y Android.',
      ['Datos', 'Actualización', 'Filtros'],
    ],
  },
  de: {
    compare: 'Drei Varianten im Vergleich',
    lab: 'Beispiele im Überblick',
    actions: [
      'Neues Fenster',
      'Duplikate ohne Umsortieren entfernen',
      'Live-Vorschau',
      'Befehle im aktiven Fenster',
      'Gemeinsame Einstellungen',
      'Text importieren',
      'Ergebnis speichern unter…',
    ],
    mac: [
      'Native Apps für macOS',
      'Entwickle ein Werkzeug, das doppelte Zeilen entfernt. Vergleiche, wie drei Varianten Fenster, Menübefehle und Dateizugriffe verwalten und wo sie den Zustand speichern.',
    ],
    oc: [
      'Notizen zu Objective-C',
      'Verfolge einen Zeiger, ein Objekt und einen Callback. Finde heraus, wer das Objekt hält und wann der Speicher freigegeben wird.',
      ['Zeiger', 'Kopieren', 'Callbacks'],
    ],
    swift: [
      'Swift in der Praxis',
      'Sage die Ausgabe kurzer Codebeispiele voraus. Untersuche Wertsemantik, Closures und die Isolation durch Actors anhand von Praxisfällen und Interviewfragen.',
      ['Wertsemantik', 'Sammlungen', 'Nebenläufigkeit'],
    ],
    ui: [
      'Oberflächen mit SwiftUI',
      'Setze eine vertraute UIKit-Interaktion mit SwiftUI um. Prüfe beim Bearbeiten, Abbrechen und Speichern, welche Ansicht die Daten hält und welche sie anzeigt.',
      ['Lokaler Zustand', 'Geteilte Werte', 'Layout'],
    ],
    py: [
      'Python-Handbuch',
      'Automatisiere Routineaufgaben aus iOS-Projekten. Beginne mit Objekten und Containern und arbeite dann mit Dateien, Abhängigkeiten, Nebenläufigkeit und Tests.',
      ['Kopieren', 'Duplikate entfernen', 'Pfade'],
    ],
    seo: [
      'Notizen zu SEO',
      'Prüfe Titel, Links und Inhalte im HTML. Lerne Suchabläufe und Werkzeuge kennen. Die aktuellen Regeln findest du in der Dokumentation der jeweiligen Plattform.',
      ['Seitentitel', 'Links', 'Alternativtext'],
    ],
    rn: [
      'React Native in der Praxis',
      'Erstelle eine Packliste mit TypeScript. Füge Einträge hinzu, hake sie ab und filtere die Liste. Vergleiche das Verhalten unter iOS und Android.',
      ['Daten', 'Aktualisieren', 'Filtern'],
    ],
  },
  ru: {
    compare: 'Сравнение трёх реализаций',
    lab: 'Краткие примеры',
    actions: [
      'Новое окно',
      'Удаление повторов с сохранением порядка',
      'Предпросмотр при вводе',
      'Команды активного окна',
      'Общие настройки',
      'Импорт текста',
      'Сохранить результат как…',
    ],
    mac: [
      'Нативная разработка для macOS',
      'Создайте утилиту для удаления повторяющихся строк. Сравните, как три версии управляют окнами, командами меню и доступом к файлам и где хранят состояние.',
    ],
    oc: [
      'Заметки об Objective-C',
      'На примере указателя, объекта и функции обратного вызова разберитесь, кто удерживает объект и когда он освобождается.',
      ['Указатели', 'Копирование', 'Обратные вызовы'],
    ],
    swift: [
      'Swift на практике',
      'Предскажите результат выполнения кода. Разберите семантику значений, замыкания и изоляцию акторов на примерах из проектов и собеседований.',
      ['Семантика значений', 'Коллекции', 'Конкурентность'],
    ],
    ui: [
      'Интерфейсы на SwiftUI',
      'Воссоздайте знакомый сценарий из UIKit. Измените данные, отмените или сохраните правку и проследите, какое представление хранит данные, а какое их показывает.',
      ['Локальное состояние', 'Общие данные', 'Компоновка'],
    ],
    py: [
      'Руководство по Python',
      'Автоматизируйте повседневные задачи в проектах для iOS. Начните с объектов и контейнеров, затем изучите файлы, зависимости, конкурентность и тесты.',
      ['Копирование', 'Удаление повторов', 'Пути'],
    ],
    seo: [
      'Заметки о SEO',
      'Изучите заголовки, ссылки и содержимое страниц в HTML. Повторите принципы поиска и сверьте действующие правила с документацией каждой платформы.',
      ['Заголовок страницы', 'Ссылки', 'Текст замены'],
    ],
    rn: [
      'React Native на практике',
      'Создайте список вещей в дорогу на TypeScript. Добавляйте, отмечайте и фильтруйте вещи, затем сравните работу списка на iOS и Android.',
      ['Данные', 'Обновление', 'Фильтрация'],
    ],
  },
  ko: {
    compare: '세 가지 구현 방식 비교',
    lab: '예제 모아보기',
    actions: [
      '새 윈도우',
      '순서를 유지하며 중복 제거',
      '실시간 미리보기',
      '활성 윈도우의 메뉴 명령',
      '공유 설정',
      '텍스트 가져오기',
      '결과를 다른 이름으로 저장',
    ],
    mac: [
      'macOS 네이티브 앱 개발',
      '중복된 줄을 제거하는 도구를 만들어 봅니다. 세 가지 구현에서 여러 윈도우와 메뉴 명령, 파일 접근 권한을 어떻게 처리하고 상태는 어디에 저장하는지 비교합니다.',
    ],
    oc: [
      'Objective-C 개발 노트',
      '포인터와 객체, 콜백의 흐름을 따라가며 누가 객체를 소유하고 언제 해제하는지 확인합니다. 이를 바탕으로 프로젝트의 메모리 문제를 찾아봅니다.',
      ['포인터', '복사', '콜백'],
    ],
    swift: [
      '실전 Swift',
      '짧은 코드의 실행 결과를 먼저 예측해 보세요. 실무 사례와 면접 질문을 통해 값 타입, 클로저, 액터 격리를 살펴봅니다.',
      ['값 타입', '컬렉션', '동시성'],
    ],
    ui: [
      'SwiftUI로 화면 만들기',
      'UIKit에서 익숙한 동작을 상태 기반 화면으로 구현합니다. 편집, 취소, 저장을 거치며 어느 뷰가 데이터를 소유하고 어느 뷰가 표시하는지 확인합니다.',
      ['로컬 상태', '값 공유와 편집', '레이아웃'],
    ],
    py: [
      'Python 개발 안내서',
      'iOS 프로젝트에서 반복하는 작업을 스크립트로 자동화합니다. 객체와 컨테이너부터 파일, 의존성, 동시성, 테스트까지 차례로 다룹니다.',
      ['복사', '중복 제거', '경로'],
    ],
    seo: [
      'SEO 학습 노트',
      'HTML에서 제목과 링크, 본문을 살펴봅니다. 검색 과정과 도구를 복습하고 플랫폼별 최신 정책은 공식 문서에서 확인하세요.',
      ['페이지 제목', '링크', '대체 텍스트'],
    ],
    rn: [
      '실전 React Native',
      'TypeScript로 여행 준비물 목록을 만들어 봅니다. 항목을 입력하고 체크하고 필터링한 뒤 iOS와 Android에서 동작을 비교합니다.',
      ['데이터', '업데이트', '필터링'],
    ],
  },
}

export function localizeGuide(key, g, lang) {
  const locale = Object.hasOwn(copy, lang) ? copy[lang] : copy.zh
  const [title, intro, labels] = locale[key] ?? [g.title, g.intro]
  return {
    title,
    intro,
    lab: key === 'mac' ? locale.compare : locale.lab,
    actions: [...locale.actions],
    labels: labels ? [...labels] : g.examples.map((row) => row[0]),
  }
}
