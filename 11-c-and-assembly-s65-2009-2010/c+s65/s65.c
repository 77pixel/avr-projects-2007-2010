
#include <avr/pgmspace.h>
#include <avr/io.h>
#include <util/delay.h>
#include <stdlib.h>

#define USTAW(x) PORTD |= (1<<(x))
#define ZERUJ(x) PORTD &= ~(1<<(x))
#define USTAWDDR(x) DDRD |= (1<<(x))
#define ZERUJDDR(x) DDRD &= ~(1<<(x))

extern void Lcd_text(void);
extern void Lcd_init(void);
extern void Lcd_cls(void);
extern void Lcd_pset(void);
extern void Lcd_kolumna(void);
extern void Lcd_box(void);

uint16_t kolor_zn, kolor_tlo,lcd_kolor;
uint8_t czcionka, xpoz, ypoz, xpoz1, ypoz1, lcd_tekst[25] = "TEST";


int main(void)
{

_delay_ms(200);

USTAWDDR(PD5);
USTAW(PD5);
 
Lcd_init();
lcd_kolor=0x0000;
Lcd_cls();

kolor_zn = 0x0000;
kolor_tlo = 0x0000;

for(;;)
	
	{
		
	ypoz=30;
	xpoz=30;
	czcionka= 8;
	Lcd_text();
		
	ypoz=80;
	xpoz=30;
	czcionka= 16;
	Lcd_text();
		
	ypoz=100;
	xpoz=30;
	czcionka= 8;
	Lcd_text();
	kolor_tlo--;
		
	}

}