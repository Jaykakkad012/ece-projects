// Pulse sensor front end: ADC on A0, hysteresis 520/500, digital pulse on D8
const int SENSOR = A0;
const int PULSE_OUT = 8;

int threshold = 520;
bool pulseState = false;

void setup()
{
  pinMode(PULSE_OUT, OUTPUT);
  digitalWrite(PULSE_OUT, LOW);

  Serial.begin(9600);
}

void loop()
{
  int signal = analogRead(SENSOR);

  if (!pulseState && signal > threshold)
  {
    pulseState = true;
    digitalWrite(PULSE_OUT, HIGH);
  }

  if (pulseState && signal < threshold - 20)
  {
    pulseState = false;
    digitalWrite(PULSE_OUT, LOW);
  }

  Serial.println(signal);

  delay(5);
}
