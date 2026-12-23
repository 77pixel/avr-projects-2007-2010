
#include <avr/pgmspace.h>
#include <avr/io.h>
#include <util/delay.h>
#include <stdlib.h>
#include <string.h>
#include "s65.h"
#include "twi_proc.c"




void zapisz_bufor(char addr[], unsigned char ofset)
{

    int i=0;
	for(i=ofset;i<35;i++)
	{
        lcd_tekst[i]=pgm_read_byte(&(addr[i]));
        if (!(lcd_tekst[i])) break;
	}
	lcd_tekst[i+1] = 0;

}


// Convert Decimal to Binary Coded Decimal (BCD)
char dec2bcd(char num)
{
  return ((num/10 * 16) + (num % 10));
}

// Convert Binary Coded Decimal (BCD) to Decimal
char bcd2dec(char num)
{
  return ((num/16 * 10) + (num % 16));
}

void int2tekst(unsigned char liczba)
{
itoa(liczba, lcd_tekst, 10);
}


void trim_tekst(void)
{
uint8_t i;

i= strlen(lcd_tekst);
lcd_tekst[i]=0x20;
lcd_tekst[i+1]=0x20;
lcd_tekst[i+2]=0;

}


void LCD_box(uint8_t px, uint8_t py, uint8_t px1, uint8_t py1, uint16_t kol)
{
	xpoz=px;
	ypoz=py;
	ypoz1=py1;
	xpoz1=px1;
	lcd_kolor=kol;
	Lcd_box();
}


void LCD_print(uint8_t px, uint8_t py, uint8_t cz, uint16_t k_tl, uint16_t k_zn)
{
	czcionka=cz;
	ypoz=py;
	xpoz=px;
	kolor_zn=k_zn;
    kolor_tlo= k_tl;
	Lcd_text();
}

void LCD_trim(uint8_t py, uint8_t cz)

{
	lcd_tekst[0]=0x20;
	lcd_tekst[1]=0x20;
	lcd_tekst[2]=0;
	czcionka=cz;
	ypoz=py;
	Lcd_text();
}

void LCD_cls(uint16_t kol)
{

	lcd_kolor=kol;
	Lcd_cls();
}


void menu(void)

{
	int i=0;
	int menu_poz=0;
	_delay_ms(300);
	LCD_cls(0x0000);
		
	while(1)                                          //petla menu
	{
		
        zapisz_bufor(string_table[menu_poz], 0);
		
	    if(bit_is_clear(PINA,PINA1))                  //zwieksz pozycje menu
		{
		_delay_ms(50);	
			if(bit_is_clear(PINA,PINA1))
			{
			menu_poz++;
			if(menu_poz>3) menu_poz=0;
			}	
	    }
		
	    if(bit_is_clear(PINA,PINA0))                  //zmniejsz pozycje menu
		{
		_delay_ms(50);	
			if(bit_is_clear(PINA,PINA1))
			{
			menu_poz--;
			if(menu_poz<0) menu_poz=2;
			}	
	    }
		
		
		
		
		
		
		
	}

}
//____________________________________________________________

int main(void)
{   //ustawienia przycisków

	USTAWDDR(PD5);
	USTAW(PD5);
	ZERUJDDR_A(PA0);
	ZERUJDDR_A(PA1);
	USTAW_A(PA0);
	USTAW_A(PA1); 
		
	_delay_ms(300);
	Twi_init();	
	Lcd_init();
	
	LCD_cls(0x0000);
	
	uint16_t i=0;
	uint16_t b=0;   
	
	for(;;)
	{
		
		int2tekst(bcd2dec(Twi_odczyt(0x02)));
		trim_tekst();		
		LCD_print(70, 60, 16, b ,0xffff);
		
		
		int2tekst(bcd2dec(Twi_odczyt(0x03)));
		trim_tekst();        
		LCD_print(30, 60, 16, b ,0xffff);
		
		if(bit_is_clear(PINA,PINA1))
		{
		b++;
		LCD_box(1, 1, 100, 175, b);
		}    	
		
		
		if(bit_is_clear(PINA,PINA0))
		{
		i++;
		LCD_box(101, 1, 131, 175, i);
		}
		
	}






}