const fs = require('fs');
const stores = [
  {id:'arbuz',name:'Arbuz',logo:'',accent:'#43A047',categories:['Продукты'],sourceUrl:'https://arbuz.kz/',snapshotDate:'2026-12-20'},
  {id:'magnum',name:'Magnum',logo:'',accent:'#E53935',categories:['Продукты'],sourceUrl:'https://magnum.kz/',snapshotDate:'2026-12-20'},
  {id:'small',name:'Small',logo:'',accent:'#2F80ED',categories:['Продукты'],sourceUrl:'https://small.kz/',snapshotDate:'2026-12-20'},
  {id:'galmart',name:'Galmart',logo:'',accent:'#43A047',categories:['Продукты'],sourceUrl:'https://galmart.kz/',snapshotDate:'2026-12-20'},
  {id:'technodom',name:'Technodom',logo:'',accent:'#5C6BC0',categories:['Электроника','Бытовая техника'],sourceUrl:'https://www.technodom.kz/',snapshotDate:'2026-12-20'},
  {id:'mechta',name:'Mechta',logo:'',accent:'#00ACC1',categories:['Электроника','Бытовая техника'],sourceUrl:'https://www.mechta.kz/',snapshotDate:'2026-12-20'},
  {id:'ozon',name:'Ozon Казахстан',logo:'',accent:'#005BFF',categories:['Продукты','Электроника','Одежда','Бытовая техника'],sourceUrl:'https://www.ozon.kz/',snapshotDate:'2026-12-20'},
  {id:'wildberries',name:'Wildberries Казахстан',logo:'',accent:'#9C27B0',categories:['Электроника','Одежда','Бытовая техника'],sourceUrl:'https://www.wildberries.ru/',snapshotDate:'2026-12-20'}
];
const items = [
  ['Молоко Петропавловское 3.2% 900 мл', 'Продукты', 295, 'https://images.unsplash.com/photo-1550583724-b2692b85b150'],
  ['Хлеб белый', 'Продукты', 280, 'https://images.unsplash.com/photo-1509440159596-0249088772ff'],
  ['Яйца десяток', 'Продукты', 850, 'https://images.unsplash.com/photo-1506976785307-8732e854ad03'],
  ['Сыр Gauda', 'Продукты', 2600, 'https://images.unsplash.com/photo-1452195100486-9cc805987862'],
  ['Кофе Jacobs 95 г', 'Продукты', 3200, 'https://images.unsplash.com/photo-1447933601403-0c6688de566e'],
  ['Макароны Barilla', 'Продукты', 950, 'https://images.unsplash.com/photo-1556761223-4c4282c73f77'],
  ['Подсолнечное масло', 'Продукты', 1450, 'https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5'],
  ['Рис 900 г', 'Продукты', 1100, 'https://images.unsplash.com/photo-1586201375761-83865001e31c'],
  ['Куриное филе', 'Продукты', 2800, 'https://images.unsplash.com/photo-1604503468506-a8da13d82791'],
  ['Йогурт натуральный', 'Продукты', 650, 'https://images.unsplash.com/photo-1571212515416-fca77acf5d?'],
  ['iPhone 15 128 ГБ', 'Электроника', 390000, 'https://images.unsplash.com/photo-1695048133142-1a20484d2569'],
  ['Samsung Galaxy S24', 'Электроника', 365000, 'https://images.unsplash.com/photo-1610945265064-0e34e5519bbf'],
  ['Ноутбук Acer Aspire', 'Электроника', 320000, 'https://images.unsplash.com/photo-1496181133206-80ce9b88a853'],
  ['Наушники Sony WH', 'Электроника', 89000, 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e'],
  ['Планшет Samsung Tab', 'Электроника', 155000, 'https://images.unsplash.com/photo-1561154464-82e9adf32764'],
  ['Смарт-часы Amazfit', 'Электроника', 56000, 'https://images.unsplash.com/photo-1523275335684-37898b6baf30'],
  ['Игровая мышь Logitech', 'Электроника', 24000, 'https://images.unsplash.com/photo-1527864550417-7fd91fc51a46'],
  ['Power Bank 20000', 'Электроника', 18000, 'https://images.unsplash.com/photo-1609091839311-d5365f9ff1c5'],
  ['Кроссовки Nike Air', 'Одежда', 52000, 'https://images.unsplash.com/photo-1542291026-7eec264c27ff'],
  ['Кроссовки Adidas', 'Одежда', 48000, 'https://images.unsplash.com/photo-1542291026-7eec264c27ff'],
  ['Куртка мужская', 'Одежда', 42000, 'https://images.unsplash.com/photo-1551028719-00167b16eac5'],
  ['Джинсы Levi\'s', 'Одежда', 34000, 'https://images.unsplash.com/photo-1542272604-787c3835535d'],
  ['Футболка хлопок', 'Одежда', 7500, 'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab'],
  ['Зимняя шапка', 'Одежда', 9000, 'https://images.unsplash.com/photo-1576871337622-98d48d1cf531'],
  ['Рюкзак спортивный', 'Одежда', 16000, 'https://images.unsplash.com/photo-1553062407-98eeb64c6a62'],
  ['Спортивный костюм', 'Одежда', 29000, 'https://images.unsplash.com/photo-1556906781-9a412961c28c'],
  ['Кофемашина DeLonghi', 'Бытовая техника', 125000, 'https://images.unsplash.com/photo-1517668808822-9ebb02f2a0e6'],
  ['Пылесос Samsung', 'Бытовая техника', 76000, 'https://images.unsplash.com/photo-1558317374-067fb5f30001'],
  ['Утюг Philips', 'Бытовая техника', 29000, 'https://images.unsplash.com/photo-1521207418485-99c705420785'],
  ['Чайник Tefal', 'Бытовая техника', 23000, 'https://images.unsplash.com/photo-1594213114663-d94db9b1ca10'],
  ['Мультиварка Polaris', 'Бытовая техника', 48000, 'https://images.unsplash.com/photo-1585515320310-259814833e62'],
  ['Блендер Moulinex', 'Бытовая техника', 33000, 'https://images.unsplash.com/photo-1570197788417-0e82375c9371'],
  ['Микроволновка LG', 'Бытовая техника', 79000, 'https://images.unsplash.com/photo-1585659722983-3a675dabf23d'],
  ['Холодильник Haier', 'Бытовая техника', 280000, 'https://images.unsplash.com/photo-1571175443880-49e1d25b2bc5'],
  ['Стиральная машина LG', 'Бытовая техника', 235000, 'https://images.unsplash.com/photo-1626806787461-102c1bfaaea1'],
  ['Кондиционер Samsung', 'Бытовая техника', 210000, 'https://images.unsplash.com/photo-1631545806609-7d17b0ab4fd3'],
  ['Принтер HP', 'Электроника', 68000, 'https://images.unsplash.com/photo-1612815154858-60aa4c59eaa6'],
  ['SSD накопитель 1 ТБ', 'Электроника', 52000, 'https://images.unsplash.com/photo-1597872200969-2b65d56bd16b'],
  ['Телевизор LG 55"', 'Электроника', 260000, 'https://images.unsplash.com/photo-1593784991095-a205069470b6'],
  ['Конвектор электрический', 'Бытовая техника', 39000, 'https://images.unsplash.com/photo-1632826883873-b0d8193c9b06']
];
const products = items.map((item,i)=>{
  const [name,category,base,image] = item;
  const eligible = stores.filter(s => s.categories.includes(category));
  const count = Math.min(eligible.length, 2 + (i%Math.min(4,eligible.length)));
  const offers = eligible.slice(0,count).map((store,j)=>{
    const price = i === 0 && store.id === 'arbuz'
      ? 295
      : Math.round((base*(1+(j-1)*0.045+(i%3)*0.012))/10)*10;
    const history = [];
    for(let d=29;d>=0;d--){
      const wave = Math.sin((d+i)/5)*base*.012;
      history.push({date:`2026-11-${String(30-d).padStart(2,'0')}`.replace('2026-11-30','2026-12-30'),price:Math.round((price+wave)/10)*10});
    }
    return {storeId:store.id,price,history};
  });
  return {id:`p${i+1}`,name,description:`${name} — популярная модель или позиция для ежедневных покупок.`,category,imageUrl:image+'?w=800&auto=format&fit=crop',offers};
});
fs.mkdirSync('assets/data',{recursive:true});
fs.writeFileSync('assets/data/stores.json',JSON.stringify(stores,null,2));
fs.writeFileSync('assets/data/products.json',JSON.stringify(products,null,2));
