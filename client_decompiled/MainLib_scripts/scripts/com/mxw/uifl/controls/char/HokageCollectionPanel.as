package com.mxw.uifl.controls.char
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.managers.ImgManager;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MBar;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MPromptWindow;
   import com.mxw.uifl.base.managers.DragManager;
   import flash.display.Sprite;
   import flash.display.Stage;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.utils.Dictionary;
   
   public class HokageCollectionPanel extends Sprite
   {
      
      private static var _currentInstance:HokageCollectionPanel;
      
      public static const CATEGORY_ROLE:String = "role";
      
      public static const CATEGORY_PET:String = "pet";
      
      private static const GRID_COLS:int = 3;
      
      private static const GRID_HGAP:int = 4;
      
      private static const GRID_VGAP:int = 4;
      
      private static const GRID_TOP:int = 2;
      
      private static const GRID_LEFT:int = 1;
      
      private static const SCROLL_PANE_X:int = 22;
      
      private static const SCROLL_PANE_W:int = 392;
      
      private static const SCROLL_INNER_W:int = 376;
      
      private static const GRID_HEIGHT:int = 344;
      
      private var _category:String = CATEGORY_ROLE;
      
      private var _data:Object;
      
      private var _itemContainer:Sprite;
      
      private var _viewport:Sprite;
      
      private var _viewportMask:Sprite;
      
      private var _scrollTrack:Sprite;
      
      private var _scrollThumb:Sprite;
      
      private var _contentHeight:Number = 0;
      
      private var _scrollOffset:Number = 0;
      
      private var _scrollThumbDragOffset:Number = 0;
      
      private var _scrollDragStage:Stage;
      
      private var _progressLabel:MGlowLabel;
      
      private var _progressBarGreen:MBar;
      
      private var _progressBarRed:MBar;
      
      private var _claimRewardBtn:MButton3;
      
      private var _emptyLabel:MGlowLabel;
      
      private var _cells:Array;
      
      private var _separator:Sprite;
      
      private var _readOnly:Boolean = false;
      
      public function HokageCollectionPanel()
      {
         super();
         this.init();
         _currentInstance = this;
         addEventListener(Event.REMOVED_FROM_STAGE,this.onPanelRemoved,false,0,true);
      }
      
      public static function showStorePrompt(param1:Sprite, param2:String, param3:int, param4:int) : void
      {
         var _loc5_:String = "确定要将一张变身卡【<font color=\'#00ff00\'>" + param2 + "</font>】放入收藏?";
         var _loc6_:String = "使用说明：放入收藏后，该变身卡将从背包中消耗1张，并完整保留所有附加属性。\n需要取出时点击对应格子即可放回背包。";
         var _loc7_:MPromptWindow = MPromptWindow.popupTextWindow(_loc5_,_loc6_,"","收藏变身卡",function():void
         {
            API.client.requestHokageCollectionStore(param3,param4);
         });
      }
      
      public static function showRemovePrompt(param1:Sprite, param2:String, param3:int, param4:int) : void
      {
         var _loc5_:String = "确定要将变身卡【<font color=\'#00ff00\'>" + param2 + "</font>】从收藏取出放回背包?";
         var _loc6_:String = "使用说明：取出后变身卡会回到背包，所有附加属性保持不变。";
         var _loc7_:MPromptWindow = MPromptWindow.popupTextWindow(_loc5_,_loc6_,"","取出变身卡",function():void
         {
            API.client.requestHokageCollectionRemove(param3,param4);
         });
      }
      
      public static function showTransformPrompt(param1:Sprite, param2:String, param3:int, param4:int) : void
      {
         var _loc5_:String = "确定要将变身卡【<font color=\'#00ff00\'>" + param2 + "</font>】切换为当前角色造型？";
         var _loc6_:String = "使用说明：切换后目标卡装备到变身槽，原变身卡自动放回收藏。";
         MPromptWindow.popupTextWindow(_loc5_,_loc6_,"","切换变身",function():void
         {
            API.client.requestHokageCollectionEquip(param3,param4);
         },"切换变身","取出",function():void
         {
            API.client.requestHokageCollectionRemove(param3,param4);
         });
      }
      
      public function set category(param1:String) : void
      {
         if(this._category == param1)
         {
            return;
         }
         this._category = param1;
         this.refreshView();
      }
      
      public function setData(param1:Object) : void
      {
         this._data = param1;
         HokageCharmWindow.updateIfShowing(this.getCharmWindowData());
         this.refreshView();
      }
      
      public function requestData() : void
      {
         if(this._readOnly)
         {
            return;
         }
         API.client.requestHokageCollectionInfo();
      }
      
      public function set readOnly(param1:Boolean) : void
      {
         if(this._readOnly == param1)
         {
            return;
         }
         this._readOnly = param1;
         this.refreshView();
      }
      
      public function get readOnly() : Boolean
      {
         return this._readOnly;
      }
      
      private function onPanelRemoved(param1:Event) : void
      {
         this.stopScrollThumbDrag();
         if(_currentInstance == this)
         {
            _currentInstance = null;
         }
      }
      
      private function init() : void
      {
         this._cells = [];
         this._separator = new Sprite();
         this._separator.graphics.beginFill(5526612,1);
         this._separator.graphics.drawRect(0,0,1,GRID_HEIGHT);
         this._separator.graphics.endFill();
         this._separator.x = 20;
         this._separator.y = GRID_TOP;
         addChild(this._separator);
         this._viewport = new Sprite();
         this._viewport.x = SCROLL_PANE_X;
         this._viewport.y = GRID_TOP;
         addChild(this._viewport);
         this._itemContainer = new Sprite();
         this._viewport.addChild(this._itemContainer);
         this._viewportMask = new Sprite();
         this._viewportMask.graphics.beginFill(16777215,1);
         this._viewportMask.graphics.drawRect(0,0,SCROLL_INNER_W,GRID_HEIGHT);
         this._viewportMask.graphics.endFill();
         this._viewport.addChild(this._viewportMask);
         this._itemContainer.mask = this._viewportMask;
         this._scrollTrack = new Sprite();
         this._scrollTrack.x = SCROLL_PANE_X + SCROLL_INNER_W + 4;
         this._scrollTrack.y = GRID_TOP;
         this._scrollTrack.graphics.beginFill(1973790,0.85);
         this._scrollTrack.graphics.drawRect(0,0,8,GRID_HEIGHT);
         this._scrollTrack.graphics.endFill();
         addChild(this._scrollTrack);
         this._scrollThumb = new Sprite();
         this._scrollThumb.graphics.beginFill(11184810,0.95);
         this._scrollThumb.graphics.drawRoundRect(1,0,6,48,6,6);
         this._scrollThumb.graphics.endFill();
         this._scrollThumb.buttonMode = true;
         this._scrollThumb.useHandCursor = true;
         this._scrollTrack.addChild(this._scrollThumb);
         this._scrollThumb.addEventListener(MouseEvent.MOUSE_DOWN,this.onScrollThumbMouseDown,false,0,true);
         this._scrollTrack.addEventListener(MouseEvent.MOUSE_DOWN,this.onScrollTrackMouseDown,false,0,true);
         this._viewport.addEventListener(MouseEvent.MOUSE_WHEEL,this.onMouseWheel,false,0,true);
         this._itemContainer.addEventListener(MouseEvent.MOUSE_UP,this.onContainerDrop,false,0,true);
         this.addEventListener(MouseEvent.MOUSE_UP,this.onContainerDrop,false,0,true);
         var _loc1_:int = GRID_TOP + GRID_HEIGHT + 4;
         var _loc2_:int = 20;
         var _loc3_:int = 64;
         var _loc4_:int = 4;
         var _loc5_:int = 220;
         var _loc6_:int = 6;
         var _loc7_:int = UIConfig.btn_width_four;
         this._progressLabel = new MGlowLabel();
         this._progressLabel.setSize(_loc3_,22);
         this._progressLabel.setPosition(_loc2_,_loc1_);
         this._progressLabel.color = UIConfig.UI_GREEN;
         this._progressLabel.align = "left";
         this._progressLabel.text = "收集进度:";
         addChild(this._progressLabel);
         var _loc8_:int = _loc2_ + _loc3_ + _loc4_;
         this._progressBarGreen = new MBarExpF();
         this._progressBarGreen.width = _loc5_;
         this._progressBarGreen.label.text = "";
         this._progressBarGreen.setBarStartXToZero();
         this._progressBarGreen.x = _loc8_;
         this._progressBarGreen.y = _loc1_;
         addChild(this._progressBarGreen);
         this._progressBarRed = new MBarHPF();
         this._progressBarRed.width = _loc5_;
         this._progressBarRed.label.text = "";
         this._progressBarRed.setBarStartXToZero();
         this._progressBarRed.x = _loc8_;
         this._progressBarRed.y = _loc1_;
         this._progressBarRed.visible = false;
         addChild(this._progressBarRed);
         this._claimRewardBtn = new MButtonF();
         this._claimRewardBtn.width = _loc7_;
         this._claimRewardBtn.text = "领取奖励";
         this._claimRewardBtn.x = _loc8_ + _loc5_ + _loc6_;
         this._claimRewardBtn.y = _loc1_ - 2;
         this._claimRewardBtn.addEventListener(MouseEvent.CLICK,this.onClaimRewardClick,false,0,true);
         addChild(this._claimRewardBtn);
         this._emptyLabel = new MGlowLabel();
         this._emptyLabel.setSize(SCROLL_PANE_W,24);
         this._emptyLabel.setPosition(SCROLL_PANE_X,GRID_TOP + (GRID_HEIGHT - 24) / 2);
         this._emptyLabel.align = "center";
         this._emptyLabel.color = UIConfig.UI_ORANGE;
         this._emptyLabel.text = "正在读取变身卡目录...";
         this._emptyLabel.visible = false;
         addChild(this._emptyLabel);
      }
      
      private function onClaimRewardClick(param1:MouseEvent) : void
      {
         if(this._readOnly)
         {
            return;
         }
         HokageCharmWindow.show(this.getCharmWindowData());
      }
      
      private function refreshView() : void
      {
         var _loc1_:Array = this.getCatalogByCategory();
         var _loc2_:Dictionary = this.getCollectedMap();
         var _loc7_:int = _loc1_ != null ? int(_loc1_.length) : 0;
         _loc1_ = this.sortByCollectedFirst(_loc1_,_loc2_);
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:HokageCollectionCell = null;
         var _loc6_:int = 0;
         while(_loc6_ < this._cells.length)
         {
            this._cells[_loc6_].dispose();
            _loc6_++;
         }
         this._cells.length = 0;
         while(this._itemContainer.numChildren > 0)
         {
            this._itemContainer.removeChildAt(0);
         }
         _loc6_ = 0;
         while(_loc6_ < _loc1_.length)
         {
            _loc5_ = new HokageCollectionCell();
            _loc5_.x = GRID_LEFT + _loc6_ % GRID_COLS * (HokageCollectionCell.WIDTH + GRID_HGAP);
            _loc5_.y = int(_loc6_ / GRID_COLS) * (HokageCollectionCell.HEIGHT + GRID_VGAP);
            _loc5_.setReadOnly(this._readOnly);
            _loc5_.setCellData(int(_loc1_[_loc6_]),this._category,_loc2_[int(_loc1_[_loc6_])] === true);
            this._itemContainer.addChild(_loc5_);
            this._cells.push(_loc5_);
            if(_loc2_[int(_loc1_[_loc6_])] === true)
            {
               _loc3_++;
            }
            _loc6_++;
         }
         _loc4_ = this._readOnly ? _loc7_ : int(_loc1_.length);
         this.updateProgressBar(_loc3_,_loc4_);
         if(this._readOnly)
         {
            this._emptyLabel.visible = _loc1_.length == 0;
            if(this._emptyLabel.visible)
            {
               this._emptyLabel.text = "对方尚未收集任何变身卡";
            }
         }
         else
         {
            this._emptyLabel.visible = _loc4_ == 0;
            if(this._emptyLabel.visible)
            {
               this._emptyLabel.text = "未读取到变身卡目录";
            }
         }
         this._itemContainer.addEventListener(Event.RESIZE,this.onResize,false,0,true);
         this.onResize(null);
         this.updateScrollPosition();
      }
      
      private function updateProgressBar(param1:int, param2:int) : void
      {
         var _loc3_:Boolean = param2 > 0 && param1 >= param2;
         if(_loc3_)
         {
            this._progressBarGreen.visible = false;
            this._progressBarRed.visible = true;
            this._progressBarRed.setData(param1,param2);
         }
         else
         {
            this._progressBarRed.visible = false;
            this._progressBarGreen.visible = true;
            this._progressBarGreen.setData(param1,param2);
         }
      }
      
      private function onResize(param1:Event) : void
      {
         var _loc2_:Number = 0;
         if(this._cells.length > 0)
         {
            _loc2_ = this._cells[this._cells.length - 1].y + HokageCollectionCell.HEIGHT;
         }
         this._itemContainer.graphics.clear();
         this._itemContainer.graphics.beginFill(0,0);
         this._itemContainer.graphics.drawRect(0,0,SCROLL_INNER_W,_loc2_ + 4);
         this._itemContainer.graphics.endFill();
         this._contentHeight = _loc2_ + 4;
         this.updateScrollPosition();
      }
      
      private function onMouseWheel(param1:MouseEvent) : void
      {
         if(this._contentHeight <= GRID_HEIGHT)
         {
            return;
         }
         this._scrollOffset -= param1.delta * 24;
         this.updateScrollPosition();
         param1.stopPropagation();
      }
      
      private function updateScrollPosition() : void
      {
         var _loc1_:Number = Math.max(0,this._contentHeight - GRID_HEIGHT);
         if(this._scrollOffset < 0)
         {
            this._scrollOffset = 0;
         }
         else if(this._scrollOffset > _loc1_)
         {
            this._scrollOffset = _loc1_;
         }
         this._itemContainer.y = -this._scrollOffset;
         this.updateScrollThumb(_loc1_);
      }
      
      private function updateScrollThumb(param1:Number) : void
      {
         var _loc2_:Number = 0;
         var _loc3_:Number = 0;
         this._scrollTrack.visible = param1 > 0;
         if(!this._scrollTrack.visible)
         {
            this._scrollThumb.y = 0;
            return;
         }
         _loc2_ = Math.max(36,GRID_HEIGHT * GRID_HEIGHT / this._contentHeight);
         this._scrollThumb.height = _loc2_;
         _loc3_ = GRID_HEIGHT - _loc2_;
         this._scrollThumb.y = param1 > 0 ? _loc3_ * this._scrollOffset / param1 : 0;
      }
      
      private function onScrollThumbMouseDown(param1:MouseEvent) : void
      {
         if(this._contentHeight <= GRID_HEIGHT)
         {
            return;
         }
         this._scrollThumbDragOffset = this._scrollThumb.mouseY;
         this.startScrollThumbDrag();
         param1.stopPropagation();
      }
      
      private function onScrollTrackMouseDown(param1:MouseEvent) : void
      {
         if(param1.target == this._scrollThumb || this._contentHeight <= GRID_HEIGHT)
         {
            return;
         }
         this._scrollThumbDragOffset = this._scrollThumb.height / 2;
         this.updateScrollFromThumbY(this._scrollTrack.mouseY - this._scrollThumbDragOffset);
         this.startScrollThumbDrag();
         param1.stopPropagation();
      }
      
      private function startScrollThumbDrag() : void
      {
         if(stage == null)
         {
            return;
         }
         this.stopScrollThumbDrag();
         this._scrollDragStage = stage;
         this._scrollDragStage.addEventListener(MouseEvent.MOUSE_MOVE,this.onScrollThumbMouseMove,false,0,true);
         this._scrollDragStage.addEventListener(MouseEvent.MOUSE_UP,this.onScrollThumbMouseUp,false,0,true);
      }
      
      private function stopScrollThumbDrag() : void
      {
         if(this._scrollDragStage == null)
         {
            return;
         }
         this._scrollDragStage.removeEventListener(MouseEvent.MOUSE_MOVE,this.onScrollThumbMouseMove);
         this._scrollDragStage.removeEventListener(MouseEvent.MOUSE_UP,this.onScrollThumbMouseUp);
         this._scrollDragStage = null;
      }
      
      private function onScrollThumbMouseMove(param1:MouseEvent) : void
      {
         this.updateScrollFromThumbY(this._scrollTrack.mouseY - this._scrollThumbDragOffset);
         param1.updateAfterEvent();
      }
      
      private function onScrollThumbMouseUp(param1:MouseEvent) : void
      {
         this.stopScrollThumbDrag();
      }
      
      private function updateScrollFromThumbY(param1:Number) : void
      {
         var _loc2_:Number = Math.max(0,this._contentHeight - GRID_HEIGHT);
         var _loc3_:Number = Math.max(0,GRID_HEIGHT - this._scrollThumb.height);
         if(_loc2_ <= 0 || _loc3_ <= 0)
         {
            this._scrollOffset = 0;
            this.updateScrollPosition();
            return;
         }
         param1 = Math.max(0,Math.min(_loc3_,param1));
         this._scrollOffset = _loc2_ * param1 / _loc3_;
         this.updateScrollPosition();
      }
      
      private function onContainerDrop(param1:MouseEvent) : void
      {
         var _loc2_:DragManager = DragManager.getInstance();
         if(_loc2_.dragData == null || _loc2_.dragSource != DragManager.ITEM_WINDOW)
         {
            return;
         }
         if(this._readOnly)
         {
            _loc2_.removeDragDataProxy();
            API.ui.addNotice("当前为查看模式,无法收藏变身卡");
            return;
         }
         var _loc3_:int = int(_loc2_.dragData.id);
         _loc2_.removeDragDataProxy();
         if(_loc3_ <= 0)
         {
            return;
         }
         var _loc4_:int = int(_loc3_ / 10000);
         if(_loc4_ != 121 && _loc4_ != 205)
         {
            API.ui.addNotice("只能放入变身卡");
            return;
         }
         var _loc5_:int = _loc4_ == 205 ? 1 : 0;
         var _loc6_:String = StringTool.getItemString(_loc3_);
         showStorePrompt(this,_loc6_,_loc3_,_loc5_);
      }
      
      private function getCatalogByCategory() : Array
      {
         if(this._data)
         {
            if(this._category == CATEGORY_PET && this._data.hasOwnProperty("petCatalog") && this._data.petCatalog is Array)
            {
               return (this._data.petCatalog as Array).concat();
            }
            if(this._category == CATEGORY_ROLE && this._data.hasOwnProperty("roleCatalog") && this._data.roleCatalog is Array)
            {
               return (this._data.roleCatalog as Array).concat();
            }
         }
         var _loc1_:Object = ImgManager.getInstance().data[ImgType.String_];
         var _loc2_:Array = [];
         var _loc3_:* = undefined;
         var _loc4_:int = 0;
         var _loc5_:Object = null;
         var _loc6_:Object = null;
         if(!_loc1_)
         {
            return _loc2_;
         }
         _loc6_ = _loc1_.hasOwnProperty("ZhuangBei") ? _loc1_.ZhuangBei : null;
         if(!_loc6_)
         {
            _loc6_ = ImgManager.getInstance().data[ImgType.ZhuangBei];
         }
         if(!_loc6_)
         {
            return _loc2_;
         }
         for(_loc3_ in _loc6_)
         {
            _loc4_ = int(_loc3_);
            if(_loc4_ > 0)
            {
               if(this._category == CATEGORY_PET)
               {
                  if(int(_loc4_ / 10000) != 205)
                  {
                     continue;
                  }
               }
               else if(int(_loc4_ / 10000) != 121)
               {
                  continue;
               }
               if(!this.isExcludedTransformCard(_loc4_))
               {
                  _loc2_.push(_loc4_);
               }
            }
         }
         _loc2_.sort(Array.NUMERIC);
         return _loc2_;
      }
      
      private function isExcludedTransformCard(param1:int) : Boolean
      {
         if(this._category == CATEGORY_PET)
         {
            return false;
         }
         return param1 == 1210001 || param1 == 1210002;
      }
      
      private function sortByCollectedFirst(param1:Array, param2:Dictionary) : Array
      {
         var _loc3_:Array = [];
         var _loc4_:Array = [];
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         if(!param1)
         {
            return [];
         }
         _loc5_ = 0;
         while(_loc5_ < param1.length)
         {
            _loc6_ = int(param1[_loc5_]);
            if(param2 != null && param2[_loc6_] === true)
            {
               _loc3_.push(_loc6_);
            }
            else
            {
               _loc4_.push(_loc6_);
            }
            _loc5_++;
         }
         if(this._readOnly)
         {
            return _loc3_;
         }
         return _loc3_.concat(_loc4_);
      }
      
      private function getCollectedMap() : Dictionary
      {
         var _loc1_:Dictionary = new Dictionary();
         var _loc2_:Array = null;
         var _loc3_:Object = null;
         if(!this._data)
         {
            return _loc1_;
         }
         _loc2_ = this._category == CATEGORY_PET ? this.getArrayByKeys(["petCollected","petCards","petItems"]) : this.getArrayByKeys(["roleCollected","roleCards","roleItems"]);
         if(!_loc2_)
         {
            return _loc1_;
         }
         for each(_loc3_ in _loc2_)
         {
            if(_loc3_ is Number || _loc3_ is int || _loc3_ is uint)
            {
               _loc1_[int(_loc3_)] = true;
            }
            else if(_loc3_ && _loc3_.hasOwnProperty("itemId"))
            {
               _loc1_[int(_loc3_.itemId)] = true;
            }
            else if(_loc3_ && _loc3_.hasOwnProperty("id"))
            {
               _loc1_[int(_loc3_.id)] = true;
            }
         }
         return _loc1_;
      }
      
      private function getArrayByKeys(param1:Array) : Array
      {
         var _loc2_:String = null;
         for each(_loc2_ in param1)
         {
            if(this._data.hasOwnProperty(_loc2_) && this._data[_loc2_] is Array)
            {
               return this._data[_loc2_] as Array;
            }
         }
         return null;
      }
      
      private function getCurrentCharm() : int
      {
         if(this._data && this._data.hasOwnProperty("totalCharm"))
         {
            return int(this._data.totalCharm);
         }
         return 0;
      }
      
      private function getCharmWindowData() : Object
      {
         var _loc1_:Object = {};
         var _loc2_:* = undefined;
         if(this._data)
         {
            for(_loc2_ in this._data)
            {
               _loc1_[_loc2_] = this._data[_loc2_];
            }
         }
         _loc1_.currentCharm = this.getCurrentCharm();
         _loc1_.readOnly = this._readOnly;
         return _loc1_;
      }
   }
}

