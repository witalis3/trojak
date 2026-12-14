#ifdef __IN_ECLIPSE__
//This is a automatic generated file
//Please do not modify this file
//If you touch this file your change will be overwritten during the next build
//This file has been generated on 2026-12-14 12:00:00

#include "Arduino.h"
#include "yack.h"
#include "SPI.h"
#include <I2C.h>
#include <PDQ_GFX.h>
#include "PDQ_ILI9341_config.h"
#include <PDQ_ILI9341.h>
#include <Bounce2.h>
#include <FrequencyTimer2.h>
#include <LCDMenuLib.h>
#include <EEPROM.h>

void LCDML_DISP_0_function();
void LCDML_DISP_1_function();
void LCDML_DISP_2_function();
void LCDML_DISP_3_function();
void LCDML_DISP_4_function();
void LCDML_DISP_5_function();
void LCDML_DISP_6_function();
void LCDML_DISP_7_function();
void LCDML_BACK_setupInit_0(void);
void LCDML_BACK_setupInit_1(void);
void encode_read();
int8_t encode_read4( void );
void linijka(int y, char zielone, char czerwone, char zielone_max, char czerwone_max);
int read_settings_from_eeprom();
void write_settings_to_eeprom(int initialize_eeprom);
void check_eeprom_for_initialization();
void check_for_dirty_configuration();
unsigned char getKey();
void show_uzas();
void show_swr();
void show_opis_smetra();
void show_smeter();
void show_filtr_cw();
void set_filtr_cw();
void set_mode();
void show_mode();
void set_att();
void show_att();
void set_rit();
void show_rit();
void set_split();
void show_split();
void show_AB();
void change_vfo();
void set_step();
void show_step();
void set_frequency(int plus_or_minus);
void show_frequency(byte ktore_vfo);
void show_down_up();
void show_enter();
void show_setup();
void show_esc();
void show_template();
void steruj_4514(byte pasmo);
void switch_bands();
uint16_t pomiar(uint8_t kanal);
void show_NO();
void setup();
void loop();
void show_IF();
void LCDML_FUNC_change_IF_loop_setup(void);
void LCDML_FUNC_change_IF_loop(void);
void LCDML_FUNC_change_IF_loop_end(void);
void show_pasma();
void LCDML_FUNC_pasma_loop_setup(void);
void LCDML_FUNC_pasma_loop(void);
void LCDML_FUNC_pasma_loop_end(void);
void show_tryby();
void LCDML_FUNC_tryb_loop_setup(void);
void LCDML_FUNC_tryb_loop(void);
void LCDML_FUNC_tryb_loop_end(void);
void show_czas_bk();
void LCDML_FUNC_czas_bk_loop_setup(void);
void LCDML_FUNC_czas_bk_loop(void);
void LCDML_FUNC_czas_bk_loop_end(void);
void show_korekcja_si();
void LCDML_FUNC_korekcja_si_loop_setup(void);
void LCDML_FUNC_korekcja_si_loop(void);
void LCDML_FUNC_korekcja_si_loop_end(void);
void show_odstep();
void LCDML_FUNC_odstep_pilotow_loop_setup(void);
void LCDML_FUNC_odstep_pilotow_loop(void);
void LCDML_FUNC_odstep_pilotow_loop_end(void);
void show_bfo_on_off();
void LCDML_FUNC_bfo_on_off_loop_setup(void);
void LCDML_FUNC_bfo_on_off_loop(void);
void LCDML_FUNC_bfo_on_off_loop_end(void);
void oe_setup();
void oe_loop();
void SetFrequency(unsigned long frequency);
void Set_BFO_Frequency(unsigned long frequency);
uint8_t read_register(uint8_t regist);
void write_register(byte regist, byte value);
void si5351_clk_setup();
void clk_disable(uint8_t clk);
void clk_enable(uint8_t clk);
void write_block(uint8_t address, uint8_t* value, uint8_t len);
void simple_set_frequency(uint32_t freq);
void setfarns(void);
word lfsr(byte n);
void rndcall(char* call);
void cstrain(void);
void commandmode(void);
void yack_loop(void);
void yackreset(void);
void yackinit(void);
void yacksave(void);
void yackinhibit(byte mode);
word yackwpm(void);
void yackspeed(byte dir, byte mode);
void yackbeat(void);
void yacktune(void);
void yackmode(byte mode);
byte yackflag(byte flag);
void yacktoggle(byte flag);
void yackerror(void);
static void key(byte mode);
void yackfarns(void);
void yackdelay(byte n);
void yackplay(byte i);
void yackchar(char c);
void yackstring(const char *p);
void yacknumber(word n);
byte yackctrlkey(byte mode);
void yackmessage(byte function, byte msgnr);
char yackiambic(byte ctrl);

#include "trojak.ino"
#include "LCDML_CONTROL.ino"
#include "LCDML_DISP.ino"
#include "LCDML_FUNC_BACKEND.ino"
#include "LCDML_FUNC_DISP.ino"
#include "OE1CGS_I2C.ino"
#include "main.ino"
#include "yack.ino"

#endif
