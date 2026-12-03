package com.mxw.roles.avatar
{
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.display.Animation;
   import com.mxw.common.gameCommon.display.CharacterItem;
   import com.mxw.common.gameCommon.display.InteractivePNG;
   import com.mxw.common.gameCommon.managers.SwfLibManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.PicTool;
   import com.mxw.roles.enums.ActionPet;
   import flash.display.BitmapData;
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.geom.Point;
   
   public class PetSprite extends Animation
   {
      
      private var _container:DisplayObjectContainer;
      
      private var _headPoint:Point = new Point();
      
      private var _petNamePane:RoleNamePane = null;
      
      private var _petRender:CharacterItem;
      
      private var _skin:int;
      
      protected var _petData:Object;
      
      public function PetSprite(param1:DisplayObjectContainer)
      {
         super();
         this._petRender = new CharacterItem();
         this.addChild(this._petRender);
         this._container = param1;
         this._petNamePane = new RoleNamePane();
      }
      
      public function destroy() : void
      {
         this._container = null;
         this._petData = null;
         this._petNamePane = null;
         this._petRender = null;
         while(numChildren > 0)
         {
            removeChildAt(0);
         }
         if(parent)
         {
            parent.removeChild(this);
         }
      }
      
      override public function get delay() : int
      {
         return int(ObjectAccessor.getFromObject(this._petData,[ActionPet.getActClass(_action),_frame + "","delay"])) || 0;
      }
      
      override protected function weatherToRender() : void
      {
         super.weatherToRender();
      }
      
      override public function get interactiveSprite() : DisplayObject
      {
         return this._petRender;
      }
      
      override public function setAction(param1:int, param2:Boolean = true, param3:Boolean = false) : void
      {
         if(_action != param1)
         {
            _action = param1;
            _frame = 0;
            _invalid = true;
            _pastTime = 0;
            _actionEnd = false;
            this.calculate();
         }
         _toLoopThisAction = param2;
      }
      
      public function get headPoint() : Point
      {
         return this._headPoint;
      }
      
      override public function get totalFrames() : int
      {
         return _crtTotalFrame;
      }
      
      override public function set frame(param1:int) : void
      {
         if(_frame != param1)
         {
            _invalid = true;
            _frame = param1;
            this.calculate();
         }
      }
      
      override public function get allActions() : Array
      {
         return _crtAllActions;
      }
      
      override public function tick(param1:int) : void
      {
         super.tick(param1);
      }
      
      override public function render() : void
      {
         if(this._petData == null && this._skin != 0)
         {
            this._petData = PicTool.getPetObject(this._skin);
            this.calculateAllActions();
         }
         this.generateCharacterItem(ActionPet.getActClass(_action),_frame);
      }
      
      public function generateCharacterItem(param1:String, param2:int) : void
      {
         var _loc4_:String = null;
         var _loc5_:BitmapData = null;
         var _loc3_:Object = ObjectAccessor.getFromObject(this._petData,[ActionPet.getActClass(_action),param2.toString()]);
         if(ObjectAccessor.getFromObject(_loc3_,"origin"))
         {
            _loc4_ = ObjectAccessor.getFromObject(_loc3_,["value","className"]);
            _loc5_ = SwfLibManager.getInstance().getBitmapDataFromClassName(_loc4_);
            if(_loc5_ == null)
            {
               _waitingRes = true;
               this._petRender.data = null;
               SwfLibManager.getInstance().addSwfToLoad(ImgUtil.getFullSwfName(ObjectAccessor.getFromObject(_loc3_,["value","swfName"])));
            }
            else
            {
               _waitingRes = false;
               this._petRender.data = _loc5_;
               this._petRender.setOrigin(ObjectAccessor.getFromObject(_loc3_,"origin"));
            }
            (this.interactiveSprite as InteractivePNG).drawBitmapHitArea();
         }
      }
      
      protected function calculateAllActions() : void
      {
         var _loc1_:String = null;
         _crtAllActions = [];
         if(this._petData)
         {
            for(_loc1_ in this._petData)
            {
               _crtAllActions.push(_loc1_);
            }
         }
      }
      
      protected function calculate() : void
      {
         var _loc2_:String = null;
         var _loc1_:Object = ObjectAccessor.getFromObject(this._petData,ActionPet.getActClass(_action));
         _crtTotalFrame = 0;
         _crtDelays = [];
         if(_loc1_)
         {
            for(_loc2_ in _loc1_)
            {
               var _loc6_:int = int(_crtTotalFrame + 1);
               _crtTotalFrame = _loc6_;
               _crtDelays[_loc2_] = ObjectAccessor.getFromObject(_loc1_,[_loc2_ + "","delay"]) || 0;
            }
         }
      }
      
      override public function checkOverMe(param1:Number, param2:Number) : Boolean
      {
         return this._petRender.bitmapHitTest();
      }
      
      public function set skin(param1:int) : void
      {
         this._skin = param1;
         this._petData = PicTool.getPetObject(this._skin);
         this.calculateAllActions();
      }
      
      public function get skin() : int
      {
         return this._skin;
      }
   }
}

