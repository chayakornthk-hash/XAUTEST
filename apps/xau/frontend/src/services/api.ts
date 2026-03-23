import axios from 'axios'

const API_BASE_URL = import.meta.env.VITE_API_URL || '/api/v1'

const api = axios.create({
  baseURL: API_BASE_URL,
  headers: {
    'Content-Type': 'application/json',
  },
})

// Types
export interface PriceData {
  symbol: string
  price: number
  change?: number
  change_percent?: number
  timestamp: string
  source: string
  latency_ms?: number
}

export interface OHLCVRecord {
  date: string
  open: number
  high: number
  low: number
  close: number
  volume: number
}

export interface OHLCVData {
  symbol: string
  interval: string
  source: string
  records: OHLCVRecord[]
  count: number
}

export interface PredictionResult {
  symbol: string
  model_type: string
  horizon: number
  metrics: {
    mse?: number
    rmse?: number
    mape?: number
    accuracy?: number
    test_samples: number
  }
  prediction: {
    prediction: number
    confidence?: number
    timestamp: string
    last_price: number
    model_type: string
  }
}

export interface BenchmarkResult {
  source_name: string
  timestamp: string
  symbol: string
  test_runs: number
  ohlcv: {
    latencies_ms: {
      avg: number
      min: number
      max: number
      p95: number
      p99: number
    }
    success_rate: number
    errors: number
  }
  realtime: {
    latencies_ms: {
      avg: number
      min: number
      max: number
      p95: number
      p99: number
    }
    success_rate: number
    errors: number
  }
}

// API Functions
export const fetchPrice = async (symbol: string = 'XAUUSD', source: string = 'yahoo'): Promise<PriceData> => {
  const response = await api.get(`/price/${symbol}?source=${source}`)
  return response.data
}

export const fetchOHLCV = async (
  symbol: string = 'XAUUSD',
  interval: string = '1d',
  days: number = 30,
  source: string = 'yahoo'
): Promise<OHLCVData> => {
  const response = await api.get(`/ohlcv/${symbol}?interval=${interval}&days=${days}&source=${source}`)
  return response.data
}

export const compareSources = async (symbol: string = 'XAUUSD') => {
  const response = await api.get(`/compare/${symbol}`)
  return response.data
}

export const predictPrice = async (
  symbol: string = 'XAUUSD',
  modelType: string = 'xgboost',
  horizon: number = 1
): Promise<PredictionResult> => {
  const response = await api.post(`/predict/${symbol}?model_type=${modelType}&horizon=${horizon}`)
  return response.data
}

export const runBenchmark = async (testRuns: number = 5) => {
  const response = await api.post(`/benchmark/data-sources?test_runs=${testRuns}`)
  return response.data
}

export const getSourceStats = async () => {
  const response = await api.get('/stats/sources')
  return response.data
}

export const compareModels = async (symbol: string = 'XAUUSD') => {
  const response = await api.get(`/models/compare?symbol=${symbol}`)
  return response.data
}

export default api
