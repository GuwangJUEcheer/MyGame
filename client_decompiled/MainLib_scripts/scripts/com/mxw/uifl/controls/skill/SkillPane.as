package com.mxw.uifl.controls.skill
{
   import com.mxw.common.API;
   import com.mxw.common.ui.Style;
   import com.mxw.uifl.base.managers.DragManager;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.events.SkillWindowEvent;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.utils.Dictionary;
   
   public class SkillPane extends Sprite
   {
      
      protected var _data:Array;
      
      protected var arrows:Array;
      
      private var _isSetDefaultSkill:Boolean;
      
      protected var cells:Array;
      
      private var _index:int;
      
      protected var dragManager:DragManager;
      
      public var _isMyself:Boolean = true;
      
      protected var showAnimationSkills:Array;
      
      private var _isLoaded:Boolean;
      
      protected var arrowDic:Dictionary;
      
      protected var cellDic:Dictionary;
      
      public function SkillPane()
      {
         super();
         this.dragManager = DragManager.getInstance();
         this.cellDic = new Dictionary();
         this.arrowDic = new Dictionary();
      }
      
      private function onEnterFrame(param1:Event) : void
      {
         var _loc2_:SkillCell = null;
         var _loc3_:Object = null;
         if(this._index < this._data.length)
         {
            _loc2_ = this.cells[this._index] as SkillCell;
            if(_loc2_)
            {
               _loc3_ = _loc2_.value;
               if(_loc3_)
               {
                  if(Boolean(_loc3_.isStudied) && _loc3_.floor > 0)
                  {
                     _loc2_.updateCellValue(_loc3_);
                  }
                  _loc2_.setSkillIcon();
                  if(_loc2_.icon)
                  {
                     _loc2_.icon.filters = _loc3_.floor > 0 ? null : Style.getDisableFilter();
                  }
                  if(this.arrows[this._index])
                  {
                     this.arrows[this._index].filters = _loc3_.floor > 0 ? null : Style.getDisableFilter();
                  }
               }
               else
               {
                  _loc2_.setCellValue(_loc3_);
                  _loc2_.setSkillIcon();
                  if(_loc2_.icon)
                  {
                     _loc2_.icon.filters = _loc3_.floor > 0 ? null : Style.getDisableFilter();
                  }
                  if(this.arrows[this._index])
                  {
                     this.arrows[this._index].filters = _loc3_.floor > 0 ? null : Style.getDisableFilter();
                  }
                  this.cellDic[_loc3_.id] = _loc2_;
                  this.arrowDic[_loc3_.id] = this.arrows[this._index];
               }
               ++this._index;
            }
         }
         else
         {
            removeEventListener(Event.ENTER_FRAME,this.onEnterFrame);
            if(!hasEventListener(MouseEvent.MOUSE_UP))
            {
               addEventListener(MouseEvent.MOUSE_UP,this.onUp);
            }
         }
      }
      
      public function setUpgradeState(param1:int, param2:Boolean) : void
      {
         var _loc3_:SkillCell = this.cellDic[param1];
         if(Boolean(_loc3_) && this._isMyself)
         {
            _loc3_.setCanUpgrade(param2 && _loc3_.value.floor < 100);
         }
      }
      
      private function onUp(param1:MouseEvent) : void
      {
         if(this.dragManager.dragData)
         {
            this.dragManager.removeDragDataProxy();
         }
      }
      
      public function updateSingleData(param1:Object) : void
      {
         var _loc3_:Object = null;
         var _loc4_:Point = null;
         var _loc5_:MovieClip = null;
         var _loc2_:SkillCell = this.cellDic[param1.id];
         if(_loc2_)
         {
            _loc3_ = _loc2_.getCellValue();
            _loc2_.setCellValue(param1);
            if(!_loc2_.icon)
            {
               _loc2_.setSkillIcon();
            }
            if(_loc2_.icon)
            {
               _loc2_.icon.filters = param1.floor > 0 ? null : Style.getDisableFilter();
            }
            if(this.arrowDic[param1.id])
            {
               this.arrowDic[param1.id].filters = param1.floor > 0 ? null : Style.getDisableFilter();
            }
         }
         if(Boolean(this.showAnimationSkills && this.showAnimationSkills.length > 0 && this.showAnimationSkills.indexOf(param1.id) != -1 && _loc3_) && Boolean(_loc3_.floor == 0) && param1.floor == 1)
         {
            _loc4_ = new Point(0,0);
            _loc4_ = _loc2_.localToGlobal(_loc4_);
            if(_loc2_.icon)
            {
               _loc5_ = BaseUtil.getMCCopy(_loc2_.icon);
               _loc5_.x = _loc4_.x;
               _loc5_.y = _loc4_.y;
               API.ui.content.showSkillDragAnimation(_loc5_,param1.id);
            }
         }
      }
      
      protected function setSelectedCell(param1:SkillCell) : void
      {
         var _loc2_:SkillWindowEvent = null;
         if(param1.getCellValue())
         {
            _loc2_ = new SkillWindowEvent(SkillWindowEvent.UI_SHOW_DETAIL);
            _loc2_.cell = param1;
            _loc2_.data = param1.getCellValue();
            EventManager.dispatchEvent(_loc2_);
         }
      }
      
      public function selectCanStudySkill(param1:int) : Boolean
      {
         var _loc2_:SkillCell = null;
         var _loc3_:Object = null;
         var _loc4_:* = undefined;
         for(_loc4_ in this.cellDic)
         {
            _loc2_ = this.cellDic[_loc4_];
            _loc3_ = _loc2_.getCellValue();
            if(Boolean(_loc3_) && Boolean(_loc3_.floor == 0) && Boolean(_loc3_.isCanStudy) && Boolean(_loc2_.iconRight))
            {
               if(param1 == -1)
               {
                  this.setSelectedCell(_loc2_);
                  return true;
               }
               if(_loc3_.studyReqSkillId == param1)
               {
                  this.setSelectedCell(_loc2_);
                  return true;
               }
            }
         }
         return false;
      }
      
      public function refreshUpgradeState() : void
      {
         var _loc1_:SkillCell = null;
         var _loc2_:* = undefined;
         for(_loc2_ in this.cellDic)
         {
            _loc1_ = this.cellDic[_loc2_];
            _loc1_.refreshUpgradeState();
         }
      }
      
      public function setData(param1:Array, param2:Boolean) : void
      {
         if(!this._isLoaded)
         {
            this._isSetDefaultSkill = param2;
            this._isLoaded = true;
         }
         else
         {
            this._isSetDefaultSkill = false;
         }
         this._data = param1;
         var _loc3_:int = int(param1.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            if(this.cells[_loc4_])
            {
               this.cells[_loc4_].isMySkill = this._isMyself;
               this.cells[_loc4_].setCellValue(param1[_loc4_]);
               this.cellDic[param1[_loc4_].id] = this.cells[_loc4_];
               this.arrowDic[param1[_loc4_].id] = this.arrows[_loc4_];
            }
            _loc4_++;
         }
         if(this._isSetDefaultSkill)
         {
            this.setDefaultSkill();
         }
      }
      
      public function get totalFloor() : int
      {
         var _loc1_:int = 0;
         var _loc2_:SkillCell = null;
         var _loc3_:Object = null;
         for(_loc3_ in this.cellDic)
         {
            _loc2_ = this.cellDic[_loc3_];
            if(_loc2_)
            {
               _loc1_ += _loc2_.getCellValue().floor;
            }
         }
         return _loc1_;
      }
      
      public function selectCanUpgradeSkill(param1:int) : Boolean
      {
         var _loc2_:SkillCell = null;
         var _loc3_:Object = null;
         var _loc4_:* = undefined;
         for(_loc4_ in this.cellDic)
         {
            _loc2_ = this.cellDic[_loc4_];
            _loc3_ = _loc2_.getCellValue();
            if(Boolean(_loc3_) && param1 == _loc3_.id)
            {
               this.setSelectedCell(_loc2_);
               return true;
            }
         }
         return false;
      }
      
      public function setStudyState(param1:int) : void
      {
         var _loc2_:SkillCell = this.cellDic[param1];
         if(_loc2_)
         {
            _loc2_.setCanStudy(true);
         }
      }
      
      public function setIcon() : void
      {
         this._index = 0;
         if(Boolean(this._data) && this._data.length > 0)
         {
            addEventListener(Event.ENTER_FRAME,this.onEnterFrame);
         }
      }
      
      public function setDefaultSkill() : void
      {
      }
   }
}

