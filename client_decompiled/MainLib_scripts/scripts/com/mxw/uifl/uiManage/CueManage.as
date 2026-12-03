package com.mxw.uifl.uiManage
{
   import com.mxw.common.API;
   import com.mxw.uifl.controls.CueGird;
   import flash.utils.Dictionary;
   import gs.TweenLite;
   
   public class CueManage
   {
      
      private static var _curManage:CueManage = null;
      
      private static const GRID_PANE_WIDTH:int = 800;
      
      private static const GRID_WIDTH:int = 40;
      
      private var nextX:int = GRID_PANE_WIDTH - GRID_WIDTH >> 1;
      
      private var _dic:Dictionary = new Dictionary();
      
      public function CueManage()
      {
         super();
      }
      
      public static function getInstance() : CueManage
      {
         if(_curManage == null)
         {
            _curManage = new CueManage();
         }
         return _curManage;
      }
      
      public function addMsg(param1:int, param2:Object) : CueGird
      {
         var _loc3_:CueGird = null;
         if(!this.checkExist(param1,param2) && this.getDicLength() < 10)
         {
            _loc3_ = new CueGird(param1,param2);
            _loc3_.alpha = 0;
            _loc3_.x = 10;
            API.ui.content.cuePane.addChild(_loc3_);
            TweenLite.to(_loc3_,2,{
               "alpha":1,
               "x":this.nextX
            });
            this.nextX -= GRID_WIDTH;
            this._dic[_loc3_.id] = _loc3_;
            return _loc3_;
         }
         return null;
      }
      
      public function delMsg(param1:int) : void
      {
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc2_:CueGird = this._dic[param1];
         if(_loc2_)
         {
            delete this._dic[param1];
         }
         for(_loc3_ in this._dic)
         {
            if(_loc3_ > param1)
            {
               _loc2_ = this._dic[_loc3_];
               if(_loc2_)
               {
                  _loc4_ = _loc2_.x + GRID_WIDTH;
                  TweenLite.to(_loc2_,2,{"x":_loc4_});
               }
            }
         }
         if(this.getDicLength() == 0)
         {
            this.nextX = GRID_PANE_WIDTH - GRID_WIDTH >> 1;
         }
         else
         {
            this.nextX += GRID_WIDTH;
         }
      }
      
      private function getDicLength() : int
      {
         var _loc1_:int = 0;
         var _loc2_:Object = null;
         for(_loc2_ in this._dic)
         {
            _loc1_++;
         }
         return _loc1_;
      }
      
      private function checkExist(param1:int, param2:Object) : Boolean
      {
         var _loc3_:CueGird = null;
         var _loc4_:Object = null;
         switch(param1)
         {
            case CueGird.TYPE_HUSONG_FAMILY_HELP:
               for(_loc4_ in this._dic)
               {
                  _loc3_ = this._dic[_loc4_];
                  if(_loc3_.type == param1)
                  {
                     return true;
                  }
               }
               break;
            case CueGird.TYPE_FRIEND:
            case CueGird.TYPE_TRADE:
            case CueGird.TYPE_HEAL:
               for(_loc4_ in this._dic)
               {
                  _loc3_ = this._dic[_loc4_];
                  if(_loc3_.type == param1 && _loc3_.data.id == param2.id)
                  {
                     return true;
                  }
               }
               break;
            case CueGird.TYPE_TEAM_INVITE:
               for(_loc4_ in this._dic)
               {
                  _loc3_ = this._dic[_loc4_];
                  if(_loc3_.type == param1 && _loc3_.data.troopId == param2.troopId)
                  {
                     return true;
                  }
               }
               break;
            case CueGird.TYPE_TEAM_APPLY:
               for(_loc4_ in this._dic)
               {
                  _loc3_ = this._dic[_loc4_];
                  if(_loc3_.type == param1 && _loc3_.data.partyCharId == param2.partyCharId)
                  {
                     return true;
                  }
               }
               break;
            case CueGird.TYPE_FAMILY_INVITE:
            case CueGird.TYPE_FAMILY_APPLY:
               for(_loc4_ in this._dic)
               {
                  _loc3_ = this._dic[_loc4_];
                  if(_loc3_.type == param1 && _loc3_.data.charId == param2.charId)
                  {
                     return true;
                  }
               }
         }
         return false;
      }
   }
}

