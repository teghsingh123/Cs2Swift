namespace Parts
{
    public static class Units
    {
        public static double ToFahrenheit(double c) { return c * 9 / 5 + 32; }
        public static double Limit(double v) { return v < -273.15 ? -273.15 : v; }
    }
}
