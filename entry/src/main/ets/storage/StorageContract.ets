/**
 * 第一阶段不进行实际本地存储，仅预留后续排行榜与设置模块的统一入口。
 */
export interface StorageContract<T> {
  load(): Promise<T>;
  save(value: T): Promise<void>;
  clear(): Promise<void>;
}
