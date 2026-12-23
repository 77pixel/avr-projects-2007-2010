

#include <avr/io.h>
#include <util/delay.h>
#include <HD44780.c>


//definiujemy wyjścia do których jest podłączony nadajnik ultradźwięków
#define us_PIN0 PD2
#define us_PIN1 PD3

#define USTAW(x) PORTD |= (1<<(x))
#define ZERUJ(x) PORTD &= ~(1<<(x))
#define USTAWDDR(x) DDRD |= (1<<(x))
#define ZERUJDDR(x) DDRD &= ~(1<<(x))

#define F_CPU        1000000                                  

void sinus_40_khz(void)
{
	USTAW(us_PIN0);
	ZERUJ(us_PIN1);
	
	// teraz czekamy połowę okresu sinosoidy
	asm volatile ("NOP"::);
	asm volatile ("NOP"::);
	asm volatile ("NOP"::);
	asm volatile ("NOP"::);
	asm volatile ("NOP"::);
	asm volatile ("NOP"::);
	
	ZERUJ(us_PIN0);
	USTAW(us_PIN1);	
	
	// teraz czekamy nieco krócej jak okres połowy sinusoidy
	// bo procesor potrzebuje nieco czasu na powrót z tej procedury
	// i ponowne do niej wejście - dopiero wtedy rozpocznie kolejną
	// sinusoidę
	
	asm volatile ("NOP"::);
	asm volatile ("NOP"::);                 
	asm volatile ("NOP"::);
	asm volatile ("NOP"::);
}

int ping(void)
{

	// procedura wysyłająca paczkę ultradźwięków
	int echo=0; // tutaj zanotujemy opóźnienie powrotu echa
	///*
	sinus_40_khz();
	sinus_40_khz();
	sinus_40_khz();
	sinus_40_khz();

	//*/
	// po wysłaniu paczki ultradźwięków wytłumiamy drgania
	// przetwornika zwierając je do masy
	
	ZERUJ(us_PIN0);
	ZERUJ(us_PIN1);
	
	//rozładowujemy pojemność przetwornika wejściowego
	//poprzez zwarcie do masy
	USTAWDDR(PD6);
	ZERUJ(PD6);
	_delay_us(50);

	// włączamy wejście
	ZERUJDDR(PD6);
		
	// teraz czekamy na powrót echa
	for(echo=0;echo<500;echo++)
		{
		if(bit_is_set(ACSR,ACO)) 
		{
			break;
        }
	}

	return echo;

}


int main (void)

{
	char lcd_txt[10];
	int odleglosc=0;
	LCD_Initalize();
	USTAWDDR(us_PIN0); 
	USTAWDDR(us_PIN1);

	LCD_Home();
	LCD_WriteText("SONAR");
	_delay_ms(1000);
	LCD_Clear();

	// zwieramy nieodwracające wejście komparatora do masy

	ZERUJDDR(PD7);
	ZERUJ(PD7);

	for (;;) 
	{
		//
		_delay_ms(500);
        odleglosc=0;
		odleglosc=ping();
		
		itoa(odleglosc, lcd_txt, 10);	
		LCD_Home();
		LCD_WriteText(lcd_txt);
		LCD_WriteText("    ");
		
	}
}
 

