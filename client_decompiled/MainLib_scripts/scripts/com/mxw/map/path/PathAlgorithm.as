package com.mxw.map.path
{
   public class PathAlgorithm
   {
      
      private var _data:IPathData;
      
      public function PathAlgorithm(param1:IPathData)
      {
         super();
         this._data = param1;
      }
      
      public function getPath(param1:int, param2:int) : Array
      {
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc10_:int = 0;
         var _loc11_:int = 0;
         var _loc12_:* = undefined;
         var _loc3_:Array = [];
         var _loc4_:Array = [];
         var _loc5_:Array = [];
         _loc6_ = 0;
         while(_loc6_ < this._data.getSize())
         {
            _loc3_[_loc6_] = _loc6_ == param1 ? 0 : -1;
            _loc4_[_loc6_] = null;
            _loc5_[_loc6_] = false;
            _loc6_++;
         }
         _loc6_ = 0;
         while(_loc6_ < _loc3_.length)
         {
            _loc10_ = -1;
            _loc11_ = -1;
            _loc7_ = 0;
            while(_loc7_ < _loc3_.length)
            {
               if(_loc3_[_loc7_] >= 0 && !_loc5_[_loc7_])
               {
                  if(_loc11_ == -1 || _loc3_[_loc7_] < _loc11_)
                  {
                     _loc10_ = _loc7_;
                     _loc11_ = int(_loc3_[_loc7_]);
                  }
               }
               _loc7_++;
            }
            if(_loc10_ == -1 || _loc10_ == param2)
            {
               break;
            }
            _loc5_[_loc10_] = true;
            _loc7_ = 0;
            while(_loc7_ < _loc3_.length)
            {
               if(!_loc5_[_loc7_])
               {
                  _loc12_ = this._data.getData(_loc10_,_loc7_);
                  if(_loc12_ != null)
                  {
                     if(_loc3_[_loc7_] == -1 || _loc3_[_loc10_] + 1 < _loc3_[_loc7_])
                     {
                        _loc3_[_loc7_] = _loc3_[_loc10_] + 1;
                        _loc4_[_loc7_] = {
                           "f":_loc10_,
                           "d":_loc12_
                        };
                     }
                  }
               }
               _loc7_++;
            }
            _loc6_++;
         }
         var _loc8_:Array = [];
         var _loc9_:int = param2;
         while(_loc4_[_loc9_] != null)
         {
            _loc8_.unshift(_loc4_[_loc9_].d);
            _loc9_ = int(_loc4_[_loc9_].f);
         }
         return _loc8_;
      }
   }
}

