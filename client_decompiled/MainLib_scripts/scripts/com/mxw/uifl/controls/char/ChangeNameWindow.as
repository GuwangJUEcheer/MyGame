package com.mxw.uifl.controls.char
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MTextInput2;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import com.mxw.uifl.events.CashShopWindowEvent;
   import flash.events.MouseEvent;
   
   public class ChangeNameWindow extends UIWindow
   {
      
      private static var _instance:ChangeNameWindow;
      
      public static const RENAME_CARD_ITEM_ID:int = 16000180;
      
      private var _itemCell:SimpleItemCell;
      
      private var _buyBtn:MButtonF;
      
      private var _nameInput:MTextInput2;
      
      private var _confirmBtn:MButtonF;
      
      private var _cancelBtn:MButtonF;
      
      private var _historyLabel:MGlowLabel;
      
      private var _historyArea:TextArea2;
      
      private var _tipLabel:MGlowLabel;
      
      private var _cardCountLabel:MGlowLabel;
      
      private var _nameLabel:MGlowLabel;
      
      private var _historyNames:Array;
      
      private var _historyLabelOrigY:Number;
      
      private var _historyAreaOrigY:Number;
      
      private var _cardCount:int = 0;
      
      public function ChangeNameWindow()
      {
         super(300,320,true);
         this._historyNames = [];
         this.init();
      }
      
      public static function show() : void
      {
         if(!_instance)
         {
            _instance = new ChangeNameWindow();
         }
         _instance.title = "角色改名";
         _instance.resetToNormalMode();
         _instance.refreshData();
         PopUpMananger.centerWindow(_instance,true);
      }
      
      public static function getInstance() : ChangeNameWindow
      {
         if(!_instance)
         {
            _instance = new ChangeNameWindow();
         }
         return _instance;
      }
      
      public static function refreshCardCount() : void
      {
         if(_instance && _instance.parent)
         {
            _instance.updateCardCount();
         }
      }
      
      public function setOtherPlayerMode(playerName:String) : void
      {
         if(_nameInput)
         {
            _nameInput.visible = false;
         }
         if(_nameLabel)
         {
            _nameLabel.visible = false;
         }
         if(_confirmBtn)
         {
            _confirmBtn.visible = false;
         }
         if(_buyBtn)
         {
            _buyBtn.visible = false;
         }
         if(_itemCell)
         {
            _itemCell.visible = false;
         }
         if(_tipLabel)
         {
            _tipLabel.visible = false;
         }
         if(_cardCountLabel)
         {
            _cardCountLabel.visible = false;
         }
         if(_historyLabel)
         {
            _historyLabel.y = _historyLabelOrigY - 82;
         }
         if(_historyArea)
         {
            _historyArea.y = _historyAreaOrigY - 82;
         }
         title = playerName + " 的历史名字";
      }
      
      public function resetToNormalMode() : void
      {
         if(_nameInput)
         {
            _nameInput.visible = true;
         }
         if(_nameLabel)
         {
            _nameLabel.visible = true;
         }
         if(_confirmBtn)
         {
            _confirmBtn.visible = true;
         }
         if(_buyBtn)
         {
            _buyBtn.visible = true;
         }
         if(_itemCell)
         {
            _itemCell.visible = true;
         }
         if(_tipLabel)
         {
            _tipLabel.visible = true;
         }
         if(_cardCountLabel)
         {
            _cardCountLabel.visible = true;
         }
         if(_historyLabel)
         {
            _historyLabel.y = _historyLabelOrigY;
         }
         if(_historyArea)
         {
            _historyArea.y = _historyAreaOrigY;
         }
      }
      
      private function init() : void
      {
         this.createItemCell();
         this.createInputArea();
         this.createHistoryArea();
         this.createButtons();
      }
      
      private function createItemCell() : void
      {
         this._itemCell = new SimpleItemCell();
         this._itemCell.setPosition(_contentBg.x + 10,_contentBg.y + 10);
         this._itemCell.itemData = ItemFactory.createSingleItem(RENAME_CARD_ITEM_ID);
         addChild(this._itemCell);
         this._tipLabel = new MGlowLabel();
         this._tipLabel.color = UIConfig.UI_ORANGE;
         this._tipLabel.text = "使用改名卡可以修改角色名称";
         this._tipLabel.setPosition(this._itemCell.x + 50,this._itemCell.y + 5);
         addChild(this._tipLabel);
         this._cardCountLabel = new MGlowLabel();
         this._cardCountLabel.color = UIConfig.UI_WHITE;
         this._cardCountLabel.setPosition(this._itemCell.x + 50,this._tipLabel.y + 18);
         addChild(this._cardCountLabel);
         this._buyBtn = new MButtonF();
         this._buyBtn.isScale9Grid = true;
         this._buyBtn.text = "购买";
         this._buyBtn.x = this._itemCell.x + 5;
         this._buyBtn.y = this._itemCell.y + 48;
         this._buyBtn.addEventListener(MouseEvent.CLICK,this.onBuyClick,false,0,true);
         addChild(this._buyBtn);
      }
      
      private function createInputArea() : void
      {
         this._nameLabel = new MGlowLabel();
         this._nameLabel.color = UIConfig.UI_WHITE;
         this._nameLabel.text = "新名字:";
         this._nameLabel.setPosition(this._itemCell.x + 50,this._itemCell.y + 50);
         addChild(this._nameLabel);
         this._nameInput = new MTextInput2();
         this._nameInput.setSize(110,24);
         this._nameInput.enableInput = true;
         this._nameInput.maxChars = 12;
         this._nameInput.x = this._nameLabel.x + 60;
         this._nameInput.y = this._nameLabel.y - 3;
         addChild(this._nameInput);
      }
      
      private function createHistoryArea() : void
      {
         this._historyLabel = new MGlowLabel();
         this._historyLabel.color = UIConfig.UI_YELLOW;
         this._historyLabel.text = "【历史名字】";
         this._historyLabel.setPosition(_contentBg.x + 10,this._nameInput.y + 35);
         this._historyLabelOrigY = this._historyLabel.y;
         addChild(this._historyLabel);
         this._historyArea = new TextArea2(UIConfig.UI_WHITE);
         this._historyArea.hasGlow = true;
         this._historyArea.width = _contentBg.width - 20;
         this._historyArea.setPosition(_contentBg.x + 10,this._historyLabel.y + 25);
         this._historyAreaOrigY = this._historyArea.y;
         addChild(this._historyArea);
      }
      
      private function createButtons() : void
      {
         this._confirmBtn = new MButtonF();
         this._confirmBtn.isScale9Grid = true;
         this._confirmBtn.text = CN.COMMON_OK;
         this._confirmBtn.x = 50;
         this._confirmBtn.y = _height - 27;
         this._confirmBtn.addEventListener(MouseEvent.CLICK,this.onConfirmClick,false,0,true);
         addChild(this._confirmBtn);
         this._cancelBtn = new MButtonF();
         this._cancelBtn.isScale9Grid = true;
         this._cancelBtn.text = CN.COMMON_CANCEL;
         this._cancelBtn.x = _width - 80;
         this._cancelBtn.y = this._confirmBtn.y;
         this._cancelBtn.addEventListener(MouseEvent.CLICK,this.onCancelClick,false,0,true);
         addChild(this._cancelBtn);
      }
      
      public function refreshData() : void
      {
         this._nameInput.text = "";
         this.updateCardCount();
         API.client.requestHistoryNames();
      }
      
      private function updateCardCount() : void
      {
         this._cardCount = API.dataCenter.getItemCountWithId(RENAME_CARD_ITEM_ID,0);
         this._cardCountLabel.text = "当前拥有:" + this._cardCount;
         if(this._cardCount > 0)
         {
            this._cardCountLabel.color = UIConfig.UI_GREEN;
         }
         else
         {
            this._cardCountLabel.color = UIConfig.UI_RED;
         }
      }
      
      public function setHistoryNames(names:Array) : void
      {
         this._historyNames = names;
         if(names && names.length > 0)
         {
            var cols:int = Math.ceil(names.length / 8);
            var str:String = "";
            var row:int = 0;
            while(row < 8)
            {
               var col:int = 0;
               while(col < cols)
               {
                  var idx:int = col * 8 + row;
                  if(idx < names.length)
                  {
                     str += idx + 1 + "." + names[idx] + "  ";
                  }
                  col++;
               }
               str += "\n";
               row++;
            }
            this._historyArea.text = str;
         }
         else
         {
            this._historyArea.text = "暂无历史名字";
         }
      }
      
      private function onBuyClick(param1:MouseEvent) : void
      {
         var evt:CashShopWindowEvent = new CashShopWindowEvent(CashShopWindowEvent.REQUEST_CASH_ITEM_INFO);
         evt.id = RENAME_CARD_ITEM_ID;
         EventManager.dispatchEvent(evt);
      }
      
      private function onConfirmClick(param1:MouseEvent) : void
      {
         var newName:String = this._nameInput.text;
         if(!newName || newName.length == 0)
         {
            API.ui.addNotice("请输入新名字！");
            return;
         }
         if(newName.length < 2 || newName.length > 12)
         {
            API.ui.addNotice("名字长度需要2-12个字符！");
            return;
         }
         if(this._cardCount <= 0)
         {
            API.ui.addNotice("改名卡不足！");
            return;
         }
         API.client.requestChangeName(newName);
      }
      
      private function onCancelClick(param1:MouseEvent) : void
      {
         PopUpMananger.removeWindow(this);
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         PopUpMananger.removeWindow(this);
      }
   }
}

