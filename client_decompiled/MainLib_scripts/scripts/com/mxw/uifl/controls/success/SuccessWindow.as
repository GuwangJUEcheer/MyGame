package com.mxw.uifl.controls.success
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.MathAD;
   import com.mxw.common.tools.LangUtilUI;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.events.SuccessWindowEvent;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   
   public class SuccessWindow extends MWindow
   {
      
      private var addArr:Array = [100,80,60,40,40,30,20];
      
      public var cell10:SuccessWindowCell;
      
      public var cell12:SuccessWindowCell;
      
      public var cell14:SuccessWindowCell;
      
      public var cell16:SuccessWindowCell;
      
      public var cell11:SuccessWindowCell;
      
      public var cell13:SuccessWindowCell;
      
      public var cell15:SuccessWindowCell;
      
      public var awardIocn:SuccessWindowCell;
      
      public var cell1:SuccessWindowCell;
      
      public var cell2:SuccessWindowCell;
      
      public var cell3:SuccessWindowCell;
      
      public var cell4:SuccessWindowCell;
      
      public var cell5:SuccessWindowCell;
      
      public var cell6:SuccessWindowCell;
      
      public var cell7:SuccessWindowCell;
      
      public var cell8:SuccessWindowCell;
      
      public var cell9:SuccessWindowCell;
      
      private var randAccTime:int;
      
      private var count:int;
      
      private var total:int;
      
      public var takeBtn:MButton3;
      
      private var _value:Array = [];
      
      private var minusArrIndex:int = 0;
      
      private var _gainItem:Object;
      
      private var _state:int;
      
      public var startBtn:MButton3;
      
      private var cellArr:Array;
      
      public var checkBox_take:MCheckBox;
      
      private var _yanshi:int;
      
      private var addArrIndex:int = 0;
      
      private var _jiangPin:DisplayObject;
      
      private var nowindex:int;
      
      private var background2:Sprite;
      
      private var background3:Sprite;
      
      public var checkBox_start:MCheckBox;
      
      private var time:int = 10;
      
      private var minusArr:Array = [20,40,50,80,100,110,120];
      
      private var index:int;
      
      private var curSelectCell:SuccessWindowCell;
      
      private var averageCount:int;
      
      private var _nowpasttime:Number;
      
      public function SuccessWindow()
      {
         super();
         this._jiangPin = BaseUtil.getLabel2(LangUtilUI.get("UI_29"),40);
         this._jiangPin.x = 88;
         this._jiangPin.y = 117;
         addChild(this._jiangPin);
         this.init();
         dats = [];
         this.setMouseEvent();
      }
      
      private function init() : void
      {
         this.newBackground();
         this.newCell();
         title = CN.SUCCESS_WINDOW_TITLE;
         this.checkBox_take = new MCheckBoxF();
         this.checkBox_take.x = 82;
         this.checkBox_take.y = 180;
         this.checkBox_take.isScale9Grid = false;
         this.checkBox_take.width = 109;
         this.checkBox_take.text = CN.SUCCESS_WINDOW_ZIDONG_LIJIANG;
         this.checkBox_take.selected = false;
         addChild(this.checkBox_take);
         this.checkBox_start = new MCheckBoxF();
         this.checkBox_start.x = 82;
         this.checkBox_start.y = 201;
         this.checkBox_start.isScale9Grid = false;
         this.checkBox_start.width = 109;
         this.checkBox_start.text = CN.SUCCESS_WINDOW_ZIDONG_KAISHI;
         this.checkBox_start.selected = false;
         addChild(this.checkBox_start);
         this.startBtn = new MButtonF();
         this.startBtn.x = 147;
         this.startBtn.y = 128;
         this.startBtn.width = UIConfig.btn_width_two;
         this.startBtn.text = CN.SELECT_CHAR_START;
         addChild(this.startBtn);
         this.takeBtn = new MButtonF();
         this.takeBtn.x = 147;
         this.takeBtn.y = 152;
         this.takeBtn.width = UIConfig.btn_width_two;
         this.takeBtn.text = CN.PRIZE_BTN;
         addChild(this.takeBtn);
         this.takeBtn.isDelay = true;
         this.takeBtn.enabled = false;
      }
      
      private function newCell() : void
      {
         var _loc1_:SuccessWindowCell = null;
         var _loc2_:int = 0;
         this.cellArr = [];
         _loc2_ = 0;
         while(_loc2_ < 5)
         {
            _loc1_ = new SuccessWindowCell();
            _loc1_.x = _loc1_.width * (_loc2_ % 5) + 11 * (_loc2_ % 5) + 12;
            _loc1_.y = _loc1_.height * (int(_loc2_ / 5)) + 1 * (int(_loc2_ / 5)) + 45;
            addChild(_loc1_);
            this.cellArr.push(_loc1_);
            _loc2_++;
         }
         this.cell6 = new SuccessWindowCell();
         this.cell6.x = 221;
         this.cell6.y = 98;
         addChild(this.cell6);
         this.cellArr.push(this.cell6);
         this.cell7 = new SuccessWindowCell();
         this.cell7.x = 221;
         this.cell7.y = 150;
         addChild(this.cell7);
         this.cellArr.push(this.cell7);
         this.cell8 = new SuccessWindowCell();
         this.cell8.x = 221;
         this.cell8.y = 202;
         addChild(this.cell8);
         this.cellArr.push(this.cell8);
         _loc2_ = 0;
         while(_loc2_ < 5)
         {
            _loc1_ = new SuccessWindowCell();
            _loc1_.x = 221 - _loc1_.width * (_loc2_ % 5) - 11 * (_loc2_ % 5);
            _loc1_.y = 254 - _loc1_.height * (int(_loc2_ / 5)) - 1 * (int(_loc2_ / 5));
            addChild(_loc1_);
            this.cellArr.push(_loc1_);
            _loc2_++;
         }
         this.cell14 = new SuccessWindowCell();
         this.cell14.x = 12;
         this.cell14.y = 202;
         addChild(this.cell14);
         this.cellArr.push(this.cell14);
         this.cell15 = new SuccessWindowCell();
         this.cell15.x = 12;
         this.cell15.y = 150;
         addChild(this.cell15);
         this.cellArr.push(this.cell15);
         this.cell16 = new SuccessWindowCell();
         this.cell16.x = 12;
         this.cell16.y = 98;
         addChild(this.cell16);
         this.cellArr.push(this.cell16);
         this.awardIocn = new SuccessWindowCell();
         this.awardIocn.x = 84;
         this.awardIocn.y = 133;
         addChild(this.awardIocn);
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         if(this.curSelectCell)
         {
            this.curSelectCell.selectState = false;
            this.curSelectCell = null;
         }
         this.removeEventListener(Event.ENTER_FRAME,this.enterFrame);
         if(this.parent)
         {
            this.parent.removeChild(this);
         }
         if(isDestroy)
         {
            while(numChildren > 0)
            {
               removeChildAt(0);
            }
            API.ui.content.destroyUIWindow(windowName);
         }
      }
      
      public function setData(param1:int, param2:Object, param3:Array, param4:int) : void
      {
         var _loc6_:int = 0;
         this._state = param1;
         this._gainItem = param2;
         this._value = param3;
         var _loc5_:int = SuccessManager.getInstance().currItemID;
         title = StringTool.getItemString(_loc5_);
         if(!this.isDatReady())
         {
            return;
         }
         if(param1)
         {
            this.setBtnEnabled(param1);
         }
         if(param3)
         {
            _loc6_ = 0;
            while(_loc6_ < param3.length)
            {
               SuccessWindowCell(this.cellArr[_loc6_]).setCellValue(param3[_loc6_]);
               this.setItemCount(this.cellArr[_loc6_],param3[_loc6_].count);
               _loc6_++;
            }
         }
         if(param2)
         {
            this.awardIocn.setCellValue(param2);
            this.setItemCount(this.awardIocn,param2.count);
         }
         if(this.checkBox_take.selected && Boolean(param2))
         {
            this.onClickTakeBtn(null);
         }
         else if(this.checkBox_start.selected && !param2)
         {
            this.automatismStart();
         }
      }
      
      private function onClickTakeBtn(param1:MouseEvent) : void
      {
         if(API.dataCenter.isPackgeFull())
         {
            API.ui.addNotice(CN.SUCCESS_WINDOW_PACK_FULL);
            return;
         }
         if(!parent)
         {
            return;
         }
         var _loc2_:SuccessWindowEvent = new SuccessWindowEvent(SuccessWindowEvent.SUCCESS_TAKE);
         EventManager.dispatchEvent(_loc2_);
         if(this.curSelectCell)
         {
            this.curSelectCell.selectState = false;
            this.curSelectCell = null;
         }
         this.nowindex = 0;
         var _loc3_:int = SuccessManager.getInstance().currItemID;
         if(API.dataCenter.isBagExistItem(_loc3_) > 0)
         {
            this.cleanAwardData();
         }
         else
         {
            this.takeBtn.enabled = false;
         }
         this.automatismStart();
      }
      
      private function setBtnEnabled(param1:int) : void
      {
         if(param1 == 0)
         {
            this.startBtn.enabled = false;
            this.takeBtn.enabled = false;
            if(this.curSelectCell)
            {
               this.curSelectCell.selectState = false;
               this.curSelectCell = null;
            }
            removeEventListener(Event.ENTER_FRAME,this.enterFrame);
         }
         else if(param1 == 1)
         {
            this.startBtn.enabled = true;
            this.takeBtn.enabled = false;
         }
         else if(param1 == 2)
         {
            this.startBtn.enabled = false;
            this.takeBtn.enabled = true;
         }
      }
      
      override protected function onDatReady() : void
      {
         if(this._value.length > 0)
         {
            this.setData(this._state,this._gainItem,this._value,1);
         }
      }
      
      public function setTakeData(param1:int, param2:int) : void
      {
         this.index = param2;
         this.setBtnEnabled(param1);
         this.takeBtn.enabled = false;
         if(param1 != 0)
         {
            this.curSelectCell = this.cellArr[0];
            SuccessWindowCell(this.cellArr[0]).selectState = true;
            this.randAccTime = MathAD.rnd(3,4);
            this.total = this.randAccTime * 16 + this.index;
            this.averageCount = this.total - this.addArr.length - this.minusArr.length;
            this._nowpasttime = 0;
            this.addArrIndex = 0;
            this.minusArrIndex = 0;
            this.count = 0;
            this.nowindex = 0;
            this.addEventListener(Event.ENTER_FRAME,this.enterFrame);
         }
      }
      
      private function cleanAwardData() : void
      {
         this.awardIocn.removeData();
         this.takeBtn.enabled = false;
      }
      
      private function startMove() : void
      {
         if(this.curSelectCell)
         {
            this.curSelectCell.selectState = false;
         }
         ++this.count;
         ++this.nowindex;
         this.count %= 16;
         this.curSelectCell = this.cellArr[this.count];
         this.curSelectCell.selectState = true;
         this._nowpasttime = 0;
      }
      
      private function setAwardData() : void
      {
         this.awardIocn.setCellValue(this.curSelectCell.getCellValue());
         this.setItemCount(this.awardIocn,this.curSelectCell.getCellValue().count);
      }
      
      private function enterFrame(param1:Event) : void
      {
         this._nowpasttime += this.time;
         if(this.nowindex < this.addArr.length)
         {
            if(this._nowpasttime == this.addArr[this.addArrIndex])
            {
               this.startMove();
               ++this.addArrIndex;
            }
         }
         else if(this.nowindex >= this.addArr.length && this.nowindex <= this.averageCount + this.addArr.length)
         {
            this.startMove();
         }
         else if(this.nowindex > this.averageCount + this.addArr.length)
         {
            if(this._nowpasttime == this.minusArr[this.minusArrIndex])
            {
               this.startMove();
               if(this.nowindex == this.total)
               {
                  this.removeEventListener(Event.ENTER_FRAME,this.enterFrame);
                  this.setAwardData();
                  this.takeBtn.enabled = true;
                  if(this.checkBox_take.selected)
                  {
                     this._yanshi = 0;
                     addEventListener(Event.ENTER_FRAME,this.yanshi_yingqu);
                  }
                  if(this.checkBox_start.selected && this.startBtn.enabled)
                  {
                     this.onClickStartBtn(null);
                  }
               }
               ++this.minusArrIndex;
            }
         }
      }
      
      private function setItemCount(param1:SuccessWindowCell, param2:int) : void
      {
         if(param2 > 1)
         {
            param1.setDataCount(param2);
         }
      }
      
      private function yanshi_yingqu(param1:Event) : void
      {
         ++this._yanshi;
         if(this._yanshi > 5)
         {
            this.onClickTakeBtn(null);
            removeEventListener(Event.ENTER_FRAME,this.yanshi_yingqu);
         }
      }
      
      private function onClickStartBtn(param1:MouseEvent) : void
      {
         if(API.dataCenter.isPackgeFull())
         {
            API.ui.addNotice(CN.SUCCESS_WINDOW_PACK_FULL);
            return;
         }
         if(!parent)
         {
            return;
         }
         var _loc2_:SuccessWindowEvent = new SuccessWindowEvent(SuccessWindowEvent.SUCCESS_START);
         EventManager.dispatchEvent(_loc2_);
      }
      
      private function newBackground() : void
      {
         background = new MWindow_background();
         background.width = 274;
         background.height = 306;
         addChild(background);
         titleTextField = new TextField();
         addChild(titleTextField);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         this.background2 = new MYellow_background();
         this.background2.x = 6;
         this.background2.y = 39;
         this.background2.width = background.width - 12;
         this.background2.height = 263;
         addChild(this.background2);
         this.background3 = new MPane_background();
         this.background3.x = 64;
         this.background3.y = 100;
         this.background3.width = 139;
         this.background3.height = 138;
         addChild(this.background3);
      }
      
      private function automatismStart() : void
      {
         var _loc1_:int = 0;
         if(this.checkBox_start.selected)
         {
            _loc1_ = SuccessManager.getInstance().currItemID;
            if(API.dataCenter.isBagExistItem(_loc1_) > 0)
            {
               this.onClickStartBtn(null);
            }
            else
            {
               this.removeEventListener(Event.ENTER_FRAME,this.enterFrame);
            }
         }
      }
      
      private function setMouseEvent() : void
      {
         this.startBtn.addEventListener(MouseEvent.CLICK,this.onClickStartBtn);
         this.takeBtn.addEventListener(MouseEvent.CLICK,this.onClickTakeBtn);
      }
   }
}

