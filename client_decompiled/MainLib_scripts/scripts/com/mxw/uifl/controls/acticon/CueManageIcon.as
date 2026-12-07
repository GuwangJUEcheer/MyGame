package com.mxw.uifl.controls.acticon
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.config.Config;
   import flash.utils.Dictionary;
   import gs.TweenLite;
   
   public class CueManageIcon
   {
      
      private static var _curManage:CueManageIcon = null;
      
      private static const GRID_WIDTH:int = 40 + 10;
      
      private static const GRID_START_X:int = -320;
      
      private static const GRID_START_Y:int = Config.STAGE_HEIGHT / 2;
      
      private var grid_target_X:int = -78;
      
      private var grid_target_Y:int = 73;
      
      private var nextX:int = this.grid_target_X;
      
      private var _showActivityBtn:Boolean;
      
      private var _iconsVisible:Boolean = true;
      
      public var _dic:Dictionary = new Dictionary();
      
      public function CueManageIcon()
      {
         super();
      }
      
      public static function getInstance() : CueManageIcon
      {
         if(_curManage == null)
         {
            _curManage = new CueManageIcon();
         }
         return _curManage;
      }
      
      public function addMsg(param1:int, param2:Object) : CueGirdIcon
      {
         var _loc3_:CueGirdIcon = null;
         if(!this.checkExist(param1,param2) && this.getDicLength() < 20)
         {
            _loc3_ = new CueGirdIcon(param1,param2);
            _loc3_.alpha = 0;
            _loc3_.visible = this._iconsVisible;
            _loc3_.x = GRID_START_X;
            _loc3_.y = GRID_START_Y;
            API.ui.content.smallMapWindow.addChild(_loc3_);
            TweenLite.to(_loc3_,2,{
               "alpha":1,
               "x":this.nextX,
               "y":this.grid_target_Y,
               "onComplete":this.layOutGrid,
               "onCompleteParams":[_loc3_]
            });
            this.nextX -= GRID_WIDTH;
            this._dic[_loc3_.id] = _loc3_;
            return _loc3_;
         }
         return null;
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
      
      public function setIconVisible(param1:Boolean) : void
      {
         var _loc2_:CueGirdIcon = null;
         this._iconsVisible = param1;
         for each(_loc2_ in this._dic)
         {
            _loc2_.visible = param1;
         }
      }
      
      private function layOutGrid(param1:CueGirdIcon) : void
      {
         var _loc2_:CueGirdIcon = null;
         for each(_loc2_ in this._dic)
         {
            _loc2_.y = this.grid_target_Y;
         }
         param1.tweenOncomplete();
      }
      
      private function checkExist(param1:int, param2:Object) : Boolean
      {
         var _loc3_:CueGirdIcon = null;
         var _loc4_:Object = null;
         switch(param1)
         {
            case CueGirdIcon.TYPE_CAOZHIJIAN_ZHAN:
            case CueGirdIcon.TYPE_LINGDANG_ZHAN:
            case CueGirdIcon.TYPE_SHILIAN_ZHAN:
            case CueGirdIcon.TYPE_FAMILYBOSS_ZHAN:
            case CueGirdIcon.TYPE_OLDPLAYER_HUIGUI:
            case CueGirdIcon.TYPE_MUYE_BATTLE:
            case CueGirdIcon.TYPE_HUSONG_ICON:
            case CueGirdIcon.TYPE_JUEDOU_ICON:
            case CueGirdIcon.TYPE_KUAFUCHARGE_ICON:
               for(_loc4_ in this._dic)
               {
                  _loc3_ = this._dic[_loc4_];
                  if(_loc3_.type == param1)
                  {
                     return true;
                  }
               }
         }
         return false;
      }
      
      private function initTargetX() : void
      {
         if(this._showActivityBtn)
         {
            this.nextX = this.grid_target_X;
         }
         else
         {
            this.nextX = this.grid_target_X + 15;
         }
      }
      
      private function relayoutIcons() : void
      {
         var _loc1_:Array = [];
         var _loc2_:CueGirdIcon = null;
         for each(_loc2_ in this._dic)
         {
            _loc1_.push(_loc2_);
         }
         _loc1_.sortOn("id",Array.NUMERIC);
         this.initTargetX();
         for each(_loc2_ in _loc1_)
         {
            _loc2_.x = this.nextX;
            _loc2_.y = this.grid_target_Y;
            this.nextX -= GRID_WIDTH;
         }
      }
      
      public function initTargetY(param1:Boolean, param2:int) : void
      {
         this._showActivityBtn = param1;
         this.grid_target_Y = param2;
         if(this.getDicLength() == 0)
         {
            this.initTargetX();
         }
         else
         {
            this.relayoutIcons();
         }
      }
      
      public function delMsg(param1:int) : void
      {
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc2_:CueGirdIcon = this._dic[param1];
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
                  TweenLite.to(_loc2_,2,{
                     "x":_loc4_,
                     "onComplete":this.layOutGrid,
                     "onCompleteParams":[_loc2_]
                  });
               }
            }
         }
         if(this.getDicLength() == 0)
         {
            this.initTargetX();
         }
         else
         {
            this.nextX += GRID_WIDTH;
         }
      }
   }
}

