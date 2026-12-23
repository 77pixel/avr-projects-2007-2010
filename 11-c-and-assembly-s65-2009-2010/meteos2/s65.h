
#define USTAW(x) PORTD |= (1<<(x))
#define ZERUJ(x) PORTD &= ~(1<<(x))
#define USTAWDDR(x) DDRD |= (1<<(x))
#define ZERUJDDR(x) DDRD &= ~(1<<(x))

#define USTAW_A(x) PORTA |= (1<<(x))
#define ZERUJ_A(x) PORTA &= ~(1<<(x))
#define USTAWDDR_A(x) DDRA |= (1<<(x))
#define ZERUJDDR_A(x) DDRA &= ~(1<<(x))

#define SW1 PINA=1

extern void Lcd_text(void);
extern void Lcd_init(void);
extern void Lcd_cls(void);
extern void Lcd_pset(void);
extern void Lcd_kolumna(void);
extern void Lcd_box(void);


volatile unsigned char lcd_tekst[35];
volatile uint16_t kolor_zn, kolor_tlo,lcd_kolor;
volatile uint8_t czcionka, xpoz, ypoz, xpoz1, ypoz1;
unsigned char minuty;
unsigned char temp;

char string_1[] PROGMEM = "MENU1";
char string_2[] PROGMEM = "MENU2";
char string_3[] PROGMEM = "MENU3";
char string_4[] PROGMEM = "Dolnygashagaa";
char string_5[] PROGMEM = "ABCDEFGHIJKL";
char string_6[] PROGMEM = "ABCDEFGHIJKLMNOP";
char string_7[] PROGMEM = "Dolnygashagaa";
char string_8[] PROGMEM = "Dolnygashagaa";

PGM_P string_table[] PROGMEM =
{
string_1,
string_2,
string_3,
string_4,
string_5,
string_6,
string_7,
string_8
};



