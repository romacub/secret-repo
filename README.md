little helper tool that was meant to be used as a 'clock' in a sense that it will mark the beginning and an end of the working session.

as of now it only can parse time and date specified in a usage message:


USAGE:
  ./operate.sh \<mode\> \[HH:MM|HH:MM dd-mm-YYYY|HH:MM dd-mm-yy|HH:MM dd-mm-|HH:MM dd-mm\]
  if date is provided as dd-mm-yy, current century will be pasted in
  if date is provided as dd-mm or dd-mm-, current century year be pasted in

MODES:
  start - sets a new time period. will exit with non-zero code if previous session was not stopped
  stop - stops an ongoing time period. will exit with non-zero code if previous session was not started
  push - update current file to the repository

note that .env file must be set up properly, as provided in the .env.example
