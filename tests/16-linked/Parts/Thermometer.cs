using System.Collections.Generic;
using System.Linq;
namespace Parts
{
    public class Thermometer
    {
        readonly List<double> values = new List<double>();
        public string Name { get; }
        public Thermometer(string name) { Name = name; }
        public void Add(double v) { values.Add(Units.Limit(v)); }
        public double Average { get { return values.Average(); } }
    }
}
