package com.mxw.roles.avatar
{
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.display.Animation;
   import com.mxw.common.gameCommon.display.CharacterItem;
   import com.mxw.common.gameCommon.display.InteractivePNG;
   import com.mxw.common.gameCommon.managers.DatManager;
   import com.mxw.common.gameCommon.managers.DatManagerEvent;
   import com.mxw.common.gameCommon.managers.SwfLibManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.PicTool;
   import com.mxw.roles.enums.MobAction;
   import flash.display.BitmapData;
   import flash.display.DisplayObject;
   import flash.geom.Point;
   
   public class MarryTableSprite extends Animation
   {
      
      private var _headPoint:Point = new Point();
      
      private var _skin:int;
      
      private var fgTableCls:Class;
      
      private var ptTableCls:Class;
      
      private var hmTableCls:Class;
      
      private var _frameData:Object;
      
      private var ci:CharacterItem;
      
      private var _skinObj:Object;
      
      public function MarryTableSprite()
      {
         super();
         this.ci = new CharacterItem();
         addChild(this.ci);
      }
      
      public function set skin(param1:int) : void
      {
         this._skin = param1;
         _invalid = true;
         this._skinObj = ImgUtil.getImg(ImgType.Marry,param1);
         if(this._skinObj == null)
         {
            DatManager.getInstance().addEventListener(DatManagerEvent.DATCOMPLETE,this.oncompleteDatSkin);
         }
         else
         {
            this.calculateAllActions();
         }
         this.setAction(MobAction.stand,false);
      }
      
      override public function get delay() : int
      {
         return int(_crtDelays[_frame]) || 100;
      }
      
      override public function get interactiveSprite() : DisplayObject
      {
         return this.ci;
      }
      
      public function get tableBmdHeight() : Number
      {
         if(this.ci.bmp)
         {
            return Math.min(200,-this.ci.bmp.y);
         }
         return 0;
      }
      
      override public function render() : void
      {
         var _loc1_:Object = null;
         var _loc2_:BitmapData = null;
         _loc1_ = ObjectAccessor.getFromObject(this._skinObj,[MobAction.ActionName[_action],_frame + ""]);
         if(_loc1_)
         {
            _loc2_ = SwfLibManager.getInstance().getBitmapDataFromClassName(ObjectAccessor.getFromObject(_loc1_,["value","className"]));
            if(_loc2_ == null)
            {
               _waitingRes = true;
               SwfLibManager.getInstance().addSwfToLoad(ImgUtil.getFullSwfName(ObjectAccessor.getFromObject(_loc1_,["value","swfName"])),true,true);
               this.ci.data = RoleReplacer.getReplacer(RoleReplacer.REPLACER_MOB);
               this.ci.setOrigin(RoleReplacer.getOrigin(RoleReplacer.REPLACER_MOB));
            }
            else
            {
               _waitingRes = false;
               this.ci.data = _loc2_;
               this.ci.setOrigin(ObjectAccessor.getFromObject(_loc1_,"origin"));
            }
            (this.interactiveSprite as InteractivePNG).drawBitmapHitArea();
         }
         else
         {
            _waitingRes = true;
            this.ci.data = RoleReplacer.getReplacer(RoleReplacer.REPLACER_MOB);
            this.ci.setOrigin(RoleReplacer.getOrigin(RoleReplacer.REPLACER_MOB));
         }
      }
      
      public function get headPoint() : Point
      {
         return this._headPoint;
      }
      
      override public function get totalFrames() : int
      {
         return _crtTotalFrame;
      }
      
      override public function get allActions() : Array
      {
         return _crtAllActions;
      }
      
      override public function tick(param1:int) : void
      {
         weatherToRender();
      }
      
      override public function set frame(param1:int) : void
      {
         if(frame != param1)
         {
            _invalid = true;
            _frame = param1;
         }
      }
      
      protected function calculate() : void
      {
         var _loc2_:String = null;
         var _loc1_:Object = ObjectAccessor.getFromObject(this._skinObj,MobAction.ActionName[_action]);
         _crtTotalFrame = 0;
         _crtDelays = [];
         if(_loc1_)
         {
            for(_loc2_ in _loc1_)
            {
               if(!isNaN(parseInt(_loc2_)))
               {
                  var _loc6_:int = int(_crtTotalFrame + 1);
                  _crtTotalFrame = _loc6_;
                  _crtDelays[_loc2_] = ObjectAccessor.getFromObject(_loc1_,[_loc2_ + "","delay"]) || 0;
               }
            }
         }
      }
      
      protected function calculateAllActions() : void
      {
         var _loc2_:String = null;
         var _loc1_:Object = this._skinObj;
         _crtAllActions = [];
         if(_loc1_)
         {
            for(_loc2_ in _loc1_)
            {
               if(_loc2_ != "info")
               {
                  _crtAllActions.push(_loc2_);
               }
            }
         }
      }
      
      override public function checkOverMe(param1:Number, param2:Number) : Boolean
      {
         return this.ci.bitmapHitTest();
      }
      
      public function get frameData() : Object
      {
         return this._frameData;
      }
      
      override public function setAction(param1:int, param2:Boolean = true, param3:Boolean = false) : void
      {
         if(_action != param1 || param3)
         {
            _action = param1;
            this.frame = 0;
            _pastTime = 0;
            _invalid = true;
            _actionEnd = false;
            this.calculate();
         }
         _toLoopThisAction = param2;
      }
      
      private function oncompleteDatSkin(param1:DatManagerEvent) : void
      {
         if(param1.datType != ImgType.Mob)
         {
            return;
         }
         this._skinObj = PicTool.getMonsterObject(this._skin);
         if(this._skinObj != null)
         {
            DatManager.getInstance().removeEventListener(DatManagerEvent.DATCOMPLETE,this.oncompleteDatSkin);
            this.calculateAllActions();
            this.setAction(_action,true,true);
         }
      }
      
      public function get skin() : int
      {
         return this._skin;
      }
   }
}

