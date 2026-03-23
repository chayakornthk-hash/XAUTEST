import { useEffect, useState } from 'react'
import {
  LineChart,
  Line,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  Legend,
  ResponsiveContainer,
  AreaChart,
  Area,
} from 'recharts'
import { fetchOHLCV, OHLCVRecord } from '../services/api'

export default function ChartPage() {
  const [data, setData] = useState<OHLCVRecord[]>([])
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState<string | null>(null)
  const [interval, setInterval] = useState('1d')
  const [days, setDays] = useState(30)

  useEffect(() => {
    loadData()
  }, [interval, days])

  const loadData = async () => {
    try {
      setLoading(true)
      setError(null)
      const result = await fetchOHLCV('XAUUSD', interval, days, 'yahoo')
      setData(result.records)
    } catch (err) {
      setError('Failed to load chart data')
      console.error(err)
    } finally {
      setLoading(false)
    }
  }

  const formatData = (records: OHLCVRecord[]) => {
    return records.map((r) => ({
      ...r,
      date: new Date(r.date).toLocaleDateString(),
      ma20: null, // Will calculate
    }))
  }

  // Calculate moving average
  const chartData = formatData(data).map((item, index, arr) => {
    if (index >= 19) {
      const sum = arr.slice(index - 19, index + 1).reduce((acc, curr) => acc + curr.close, 0)
      return { ...item, ma20: sum / 20 }
    }
    return item
  })

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
        <div>
          <h2 className="text-2xl font-bold text-gray-900">Chart Analysis</h2>
          <p className="text-gray-600">Historical gold price data</p>
        </div>
        
        {/* Controls */}
        <div className="flex gap-2">
          <select
            value={interval}
            onChange={(e) => setInterval(e.target.value)}
            className="px-3 py-2 border border-gray-300 rounded-lg text-sm focus:ring-2 focus:ring-gold-500 focus:border-gold-500"
          >
            <option value="1d">Daily</option>
            <option value="1wk">Weekly</option>
            <option value="1mo">Monthly</option>
          </select>
          <select
            value={days}
            onChange={(e) => setDays(Number(e.target.value))}
            className="px-3 py-2 border border-gray-300 rounded-lg text-sm focus:ring-2 focus:ring-gold-500 focus:border-gold-500"
          >
            <option value={30}>30 Days</option>
            <option value={90}>3 Months</option>
            <option value={180}>6 Months</option>
            <option value={365}>1 Year</option>
          </select>
        </div>
      </div>

      {loading ? (
        <div className="flex items-center justify-center h-96">
          <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-gold-600"></div>
        </div>
      ) : error ? (
        <div className="card bg-red-50 border border-red-200">
          <p className="text-red-700">{error}</p>
          <button onClick={loadData} className="btn-primary mt-4">Retry</button>
        </div>
      ) : (
        <>
          {/* Price Chart */}
          <div className="card">
            <h3 className="font-semibold text-gray-900 mb-4">Price Chart</h3>
            <ResponsiveContainer width="100%" height={400}>
              <AreaChart data={chartData}>
                <defs>
                  <linearGradient id="colorPrice" x1="0" y1="0" x2="0" y2="1">
                    <stop offset="5%" stopColor="#F59E0B" stopOpacity={0.3}/>
                    <stop offset="95%" stopColor="#F59E0B" stopOpacity={0}/>
                  </linearGradient>
                </defs>
                <CartesianGrid strokeDasharray="3 3" stroke="#E5E7EB" />
                <XAxis dataKey="date" tick={{fontSize: 12}} />
                <YAxis domain={['auto', 'auto']} tick={{fontSize: 12}} />
                <Tooltip
                  contentStyle={{
                    backgroundColor: 'white',
                    border: '1px solid #E5E7EB',
                    borderRadius: '8px',
                  }}
                />
                <Legend />
                <Area
                  type="monotone"
                  dataKey="close"
                  stroke="#F59E0B"
                  strokeWidth={2}
                  fillOpacity={1}
                  fill="url(#colorPrice)"
                  name="Close Price"
                />
                <Line
                  type="monotone"
                  dataKey="ma20"
                  stroke="#6366F1"
                  strokeWidth={1.5}
                  dot={false}
                  name="MA20"
                />
              </AreaChart>
            </ResponsiveContainer>
          </div>

          {/* OHLC Data */}
          <div className="card">
            <h3 className="font-semibold text-gray-900 mb-4">Recent Data</h3>
            <div className="overflow-x-auto">
              <table className="min-w-full divide-y divide-gray-200">
                <thead className="bg-gray-50">
                  <tr>
                    <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Date</th>
                    <th className="px-4 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">Open</th>
                    <th className="px-4 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">High</th>
                    <th className="px-4 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">Low</th>
                    <th className="px-4 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">Close</th>
                    <th className="px-4 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">Volume</th>
                  </tr>
                </thead>
                <tbody className="bg-white divide-y divide-gray-200">
                  {data.slice(-10).reverse().map((record, idx) => (
                    <tr key={idx}>
                      <td className="px-4 py-3 text-sm text-gray-900">
                        {new Date(record.date).toLocaleDateString()}
                      </td>
                      <td className="px-4 py-3 text-sm text-right text-gray-900">{record.open.toFixed(2)}</td>
                      <td className="px-4 py-3 text-sm text-right text-green-600">{record.high.toFixed(2)}</td>
                      <td className="px-4 py-3 text-sm text-right text-red-600">{record.low.toFixed(2)}</td>
                      <td className="px-4 py-3 text-sm text-right font-medium text-gray-900">{record.close.toFixed(2)}</td>
                      <td className="px-4 py-3 text-sm text-right text-gray-600">{record.volume.toLocaleString()}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        </>
      )}
    </div>
  )
}
