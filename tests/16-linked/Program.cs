// The classes used here are in other files, which the converter must find by itself.
using System;
using Parts;

var t = new Thermometer("kitchen");
t.Add(20.5); t.Add(22);
Console.WriteLine(t.Name + " " + t.Average + " " + Units.ToFahrenheit(t.Average));
