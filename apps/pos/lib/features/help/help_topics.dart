/// One thing to learn, in short steps. Words between asterisks are the
/// names on the buttons; a test checks that each one is really in the app.
class HelpTopic {
  const HelpTopic(this.title, this.steps, {this.also = ''});

  final String title;
  final List<String> steps;

  /// Other words people may look for.
  final String also;
}

/// Everything the app's help knows, by what someone is trying to do.
const helpTopics = <String, List<HelpTopic>>{
  'Taking orders': [
    HelpTopic('Sell a drink', [
      'Tap the price of the size they want. It goes on the order.',
      'To choose sweetness, ice or add-ons first, tap the name instead.',
      'Tap *Pay*, then how they are paying.',
      'For cash, tap a bill or type what they gave you. The app shows the change.',
      'Tap *Complete sale*, then write the receipt from what it shows.',
    ], also: 'order cash change receipt'),
    HelpTopic(
      'Change or remove something on the order',
      [
        'Tap a line on the order to change its size, add-ons or note.',
        'Swipe a line away to remove it. *Undo* brings it back.',
        '*Clear* empties the whole order.',
      ],
      also: 'edit delete mistake cancel',
    ),
    HelpTopic('Find something quickly', [
      'Tap the search box and type part of the name. On a keyboard, press / first.',
      'Hold down an item to add it to the favourites on Quick picks.',
    ], also: 'search favourite'),
    HelpTopic('Mark something sold out', [
      'Hold down the item on the menu.',
      'Tap *Sold out today*. It comes back by itself when the next day opens.',
    ], also: 'unavailable out of stock 86'),
    HelpTopic('Put an order on a table', [
      'Tap *Table* on the order and choose one, or open *Tables* and tap a free one.',
      'Tap *Pay later* to keep the order open until they leave.',
      'To add more, open the table and tap *Take another order*.',
    ], also: 'dine in seat bill out'),
    HelpTopic('See what still has to be made', [
      'Open the queue with the coffee machine button at the top.',
      'Tap an order as it is started, ready and handed over.',
    ], also: 'kitchen bar queue prepare'),
  ],
  'Discounts': [
    HelpTopic('Give a senior or PWD discount', [
      'Tap *Discount* on the order, then *Senior / PWD*.',
      'Type the number and name from the ID if there is time. Both can be left empty.',
      'If friends are sharing the bill, tap *Only some items are theirs* or set how many people share it.',
      'Tap *Apply discount*. The app works out the 20% and the VAT.',
    ], also: 'osca id athlete naac vat exempt 20%'),
    HelpTopic('Take something off for another reason', [
      'Tap *Discount*, then *Promo / other*.',
      'Type how much and why. The owner can see it in Activity.',
    ], also: 'promo free'),
  ],
  'Payments': [
    HelpTopic('Take GCash or Maya', [
      'Tap *Pay* and choose GCash or Maya. Show the QR code if one is set up.',
      'Wait until the payment shows on the café\'s own phone or app, not the customer\'s.',
      'If you like, take a picture of their receipt. A reference number is never needed.',
      'Tap *Complete sale*.',
    ], also: 'qr online e-wallet photo'),
    HelpTopic('Split a bill', [
      'Tap *Split* on the order.',
      'Choose *Equally*, *By item* or *Amount*, and take each part as it is paid.',
      'Parts can be paid in different ways.',
    ], also: 'share go dutch kkb'),
    HelpTopic('Let someone pay later', [
      'Tap *Pay later* and give the order a name.',
      'It waits under *Unpaid orders*, today and on later days, until it is paid.',
      'Only regulars the owner trusts can have it put on their account.',
    ], also: 'utang tab account credit owe'),
    HelpTopic('Take a payment on an account', [
      'Open *Customers* and tap the person.',
      'Tap *Take a payment*. The oldest order is paid first.',
      '*Copy a reminder* makes a polite message to send yourself.',
    ], also: 'utang debt owe collect'),
  ],
  'Fixing mistakes': [
    HelpTopic('Cancel an order that was paid', [
      'Open *Orders* and tap the order.',
      'Tap *Void order*, choose why, and give back the money it shows.',
      'Say whether it was already made, so the stock stays right.',
    ], also: 'void wrong cancel'),
    HelpTopic('Give part of the money back', [
      'Open *Orders* and tap the order.',
      'Tap *Refund*, type how much and why.',
      'Money goes back the way it was paid.',
    ], also: 'refund return spilled'),
    HelpTopic('Find an old order', [
      'Open *Orders* and choose the day.',
      'Search by number, name, item or amount.',
    ], also: 'history past receipt'),
  ],
  'Regulars': [
    HelpTopic('Save a regular', [
      'Open *Customers* and tap *Add a regular*.',
      'Ask first, then turn on *They said yes to being saved here*.',
      'Write down allergies if they have any. They show on every order.',
    ], also: 'customer loyalty privacy'),
    HelpTopic('Use the stamp card', [
      'Tap *Add name* on the order and choose the person. Stamps count by themselves.',
      'When the card is full, the order offers the free drink.',
      'Stamps from a paper card can be added under *Customers*.',
    ], also: 'loyalty free reward points'),
    HelpTopic('Take a cake order', [
      'Open *Cakes* and tap *Take a cake order*.',
      'Fill in who, when, the words on it and the price. Add a picture if there is one.',
      '*Add a deposit* takes money now. It counts as sales only when the cake is picked up.',
    ], also: 'birthday deposit pickup'),
  ],
  'Opening and closing': [
    HelpTopic('Open the day', [
      'Count the cash in the drawer and type it, or tap *Count bills and coins*.',
      'Tap *Open the day*.',
    ], also: 'start float drawer'),
    HelpTopic('Close the day', [
      'A manager or the owner opens the menu button at the top and taps *Close the day*.',
      'Settle or keep the open tabs, then check the online payments.',
      'Count the drawer before looking at what should be there.',
      'The app shows if it is over or short, and what to put in the safe.',
    ], also: 'end cash count short over safe'),
    HelpTopic('Clock in and out', [
      'Open *Time clock*, tap your name, then *Clock in*, *Start a break* or *Clock out*.',
      'Not on the list? Add the name under *Staff*.',
    ], also: 'hours shift attendance break'),
  ],
  'For the owner and managers': [
    HelpTopic('Change a price', [
      'Open *Menu* and tap the item. Type the new price and tap *Save*.',
      'To change it on another day, tap *Set new prices for later*.',
      'To change many at once, save the menu as a spreadsheet, edit it and load it back. You see every change before it is made.',
    ], also: 'menu edit increase csv excel'),
    HelpTopic('Keep the records safe', [
      'The app saves a copy on this device each time a day is closed.',
      'The owner opens *Backups* and taps *Save a copy* to keep one on a USB drive or another device. Do it every week.',
      'Keep the recovery code on paper, away from the café. Without it a locked backup cannot be opened by anyone.',
    ], also: 'backup restore usb lost'),
    HelpTopic('Move to another device', [
      'On the old device, open *Backups* and tap *Save a copy*.',
      'Install the app on the new one and tap *Restore a backup*.',
      'Type the recovery code when it asks. Then stop selling on the old device.',
    ], also: 'new phone tablet transfer'),
    HelpTopic('See how the café is doing', [
      'Open *Reports* and choose the days. *Story* tells the same day in a few lines.',
      'Tap Save in Reports for a PDF or a spreadsheet, for example for the accountant.',
    ], also: 'sales profit pdf export accountant'),
    HelpTopic('Change or reset the password', [
      'Open *Settings* and tap *Change the password*. Do it when someone leaves.',
      'Forgotten? Tap *Forgot it?* on the lock screen and use the recovery code.',
    ], also: 'pin login locked'),
  ],
};

/// One small thing worth knowing, a different one each day.
const tips = [
  'Hold down an item to mark it sold out or make it a favourite.',
  'Tap the name of an item to choose sweetness, ice and add-ons.',
  'Swipe a line on the order to remove it.',
  'Choose a regular by name and their usual is one tap away.',
  'Tap Same as order to repeat what was just sold.',
  'A picture of a GCash receipt is kept with its order.',
  'New here? Help has a practice café where nothing is saved.',
  'Count by bill when closing, and the app says which ones go to the safe.',
  'Friends sharing a senior\'s bill? Set how many people share it.',
  'Hide the queue or keep it beside the menu on a wide screen.',
];

String tipFor(DateTime day) =>
    tips[DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay %
        tips.length];
