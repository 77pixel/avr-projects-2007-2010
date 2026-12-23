void Twi_init(void)
{ 
  DDRC =0b00000000;
  PORTC=0b00000011; 
  TWSR =0b00000000;    // Preskaler = 1  ->> TWPS1=0 TWPS0=0
  TWBR =0b00100000; 
}

unsigned char Twi_odczyt(unsigned char adres_rejestru)
 {
  unsigned char odczyt;     
  TWCR =(1 << TWINT) | (1 << TWSTA) | ( 1 << TWEN );
  while(!(TWCR & (1 << TWINT))); 
  TWDR =0xA0; 
  TWCR =(1 << TWINT) | (1 << TWEN);
  while(!(TWCR & (1 << TWINT))); 
  TWDR =adres_rejestru;
  TWCR =(1 << TWINT) | (1 << TWEN);
  while(!(TWCR & (1 << TWINT))); 
  TWCR =(1 << TWINT) | (1 << TWSTA) | ( 1 << TWEN );
  while(!(TWCR & (1 << TWINT))); 
  TWDR =0xA0 | 0x01; 
  TWCR =(1 << TWINT) | (1 << TWEN);
  while(!(TWCR & (1 << TWINT))); 
  TWCR =(1 << TWINT) | (1 << TWEN);
  while(!(TWCR & (1 << TWINT))); 
  odczyt =TWDR;     
  TWCR =(1 << TWINT) | (1<<TWEN) | (1<<TWSTO);
  return(odczyt);
}

void Twi_zapis(unsigned char adres_rejestru, unsigned char liczba)
 {
  TWCR =(1 << TWINT) | (1 << TWSTA) | ( 1 << TWEN );
  while(!(TWCR & (1 << TWINT)));
  TWDR =0xA0; 
  TWCR =(1 << TWINT) | (1 << TWEN);
  while(!(TWCR & (1 << TWINT)));
  TWDR =adres_rejestru; 
  TWCR =(1 << TWINT) | (1 << TWEN);
  while(!(TWCR & (1 << TWINT)));
  TWDR =liczba;
  TWCR =(1 << TWINT) | (1 << TWEN);
  while(!(TWCR & (1 << TWINT))); 
  TWCR =(1 << TWINT) | (1<<TWEN) | (1<<TWSTO);
}