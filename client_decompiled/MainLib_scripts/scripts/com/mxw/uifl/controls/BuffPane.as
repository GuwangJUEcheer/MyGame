package com.mxw.uifl.controls
{
   import com.mxw.uifl.api.IBuffPane;
   import com.mxw.uifl.base.core.BUI;
   import com.mxw.uifl.events.BuffEvent;
   import flash.display.Sprite;
   
   public class BuffPane extends BUI implements IBuffPane
   {
      
      public static const TYPE_SKILL:int = 0;
      
      public static const TYPE_FAMILY:int = 1;
      
      public static const TYPE_ITEM:int = 2;
      
      private var _holdTime:int = 0;
      
      private var _autoRemove:Boolean;
      
      public function BuffPane()
      {
         super();
         var _loc1_:Sprite = new Sprite();
         addChild(_loc1_);
         _loc1_.graphics.beginFill(16711680,1);
         _loc1_.graphics.drawRect(0,0,700,170);
         _loc1_.graphics.endFill();
         this.mask = _loc1_;
         this.width = 700;
         this.height = 40;
      }
      
      public function removeAllBuffs() : void
      {
         var _loc2_:* = undefined;
         var _loc4_:BuffCell = null;
         var _loc1_:int = numChildren;
         var _loc3_:* = int(_loc1_ - 1);
         while(_loc3_ >= 0)
         {
            _loc2_ = getChildAt(_loc3_);
            if(_loc2_ is BuffCell)
            {
               _loc4_ = getChildAt(_loc3_) as BuffCell;
               if(_loc4_)
               {
                  _loc4_.removeData();
                  this.removeChild(_loc4_);
               }
            }
            _loc3_--;
         }
      }
      
      private function onBuffOver(param1:BuffEvent) : void
      {
         this.removeBuff(param1.skillId);
      }
      
      public function set autoRemove(param1:Boolean) : void
      {
         this._autoRemove = param1;
      }
      
      public function initBuffs(param1:Array) : void
      {
         var _loc2_:Object = null;
         for each(_loc2_ in param1)
         {
            this.addBuff(_loc2_);
         }
      }
      
      private function doLayout() : void
      {
         var _loc2_:int = 0;
         var _loc3_:BuffCell = null;
         var _loc4_:int = 0;
         var _loc1_:int = numChildren;
         if(_loc1_ <= 18)
         {
            _loc2_ = 0;
            while(_loc2_ < _loc1_ - 1)
            {
               _loc3_ = getChildAt(_loc2_ + 1) as BuffCell;
               if(_loc3_)
               {
                  _loc3_.x = _loc2_ % 6 * 41;
                  _loc3_.y = int(_loc2_ / 6) * 41;
               }
               _loc2_++;
            }
         }
         else
         {
            _loc4_ = _loc1_ % 3 == 0 ? int(_loc1_ / 3) : int(_loc1_ / 3 + 1);
            _loc2_ = 0;
            while(_loc2_ < _loc1_ - 1)
            {
               _loc3_ = getChildAt(_loc2_ + 1) as BuffCell;
               if(_loc3_)
               {
                  _loc3_.x = _loc2_ % _loc4_ * 41;
                  _loc3_.y = int(_loc2_ / _loc4_) * 41;
               }
               _loc2_++;
            }
         }
      }
      
      public function removeBuff(param1:int) : void
      {
         var _loc2_:BuffCell = this.getCell(param1);
         if(!_loc2_)
         {
            return;
         }
         _loc2_.removeData();
         this.removeChild(_loc2_);
         this.doLayout();
      }
      
      private function getCell(param1:int) : BuffCell
      {
         var _loc3_:* = undefined;
         var _loc2_:int = numChildren;
         var _loc4_:int = 0;
         while(_loc4_ < _loc2_)
         {
            _loc3_ = getChildAt(_loc4_);
            if(_loc3_ is BuffCell && BuffCell(_loc3_).skill["skillId"] == param1)
            {
               return getChildAt(_loc4_) as BuffCell;
            }
            _loc4_++;
         }
         return null;
      }
      
      public function addBuff(param1:Object) : void
      {
         var _loc4_:* = undefined;
         var _loc6_:BuffCell = null;
         if(!param1.hasOwnProperty("type"))
         {
            param1.type = TYPE_SKILL;
         }
         var _loc2_:int = numChildren;
         var _loc3_:Boolean = false;
         var _loc5_:int = 0;
         while(_loc5_ < _loc2_)
         {
            _loc4_ = getChildAt(_loc5_);
            if(_loc4_ is BuffCell && BuffCell(_loc4_).skill["type"] == param1["type"] && BuffCell(_loc4_).skill["skillId"] == param1["skillId"])
            {
               if(param1.type == TYPE_SKILL)
               {
                  BuffCell(getChildAt(_loc5_)).updateSkillData(param1,this._autoRemove);
                  if(param1.updateToolTip)
                  {
                     BuffCell(getChildAt(_loc5_)).forceUpdateToolTip();
                  }
               }
               else if(param1.type == TYPE_ITEM)
               {
                  BuffCell(getChildAt(_loc5_)).updateItemData(param1,this._autoRemove);
               }
               else if(param1.type == TYPE_FAMILY)
               {
                  BuffCell(getChildAt(_loc5_)).updateFamilyData(param1,this._autoRemove);
               }
               _loc3_ = true;
            }
            _loc5_++;
         }
         if(!_loc3_)
         {
            _loc6_ = new BuffCell();
            _loc6_.setData(param1,this._autoRemove);
            _loc6_.addEventListener(BuffEvent.OVER,this.onBuffOver,false,0,true);
            addChild(_loc6_);
         }
         this.doLayout();
      }
      
      public function tick(param1:int) : void
      {
         var _loc3_:* = undefined;
         this._holdTime += param1;
         if(this._holdTime < 1000)
         {
            return;
         }
         var _loc2_:int = numChildren;
         var _loc4_:int = 0;
         while(_loc4_ < _loc2_)
         {
            _loc3_ = getChildAt(_loc4_);
            if(_loc3_ is BuffCell)
            {
               BuffCell(_loc3_).setCD(this._holdTime);
            }
            _loc4_++;
         }
         this._holdTime = 0;
      }
   }
}

